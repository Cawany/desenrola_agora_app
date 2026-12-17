import Foundation

/// Tira da descrição do banco só o nome de quem recebeu (ou pagou).
/// A descrição original continua salva em `Transacao.loja`.
enum NomeLimpo {
    static func de(_ transacao: Transacao) -> String {
        // Sem nome conhecido, o servidor repete a descrição em `favorecidoNome`: aí é preciso limpar.
        if let nome = transacao.favorecidoNome?.trimmingCharacters(in: .whitespaces),
           !nome.isEmpty, nome != transacao.loja.trimmingCharacters(in: .whitespaces) {
            return capitalizar(nome)
        }
        return extrair(de: transacao.loja)
    }

    static func extrair(de descricao: String) -> String {
        let original = descricao.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !original.isEmpty else { return "Sem descrição" }

        // "COMPRA CARTAO VISA - SUPERLAR LJ 08 - DOCTO: 500139": o nome é o 1º pedaço com algo útil.
        let pedacos = original
            .replacingOccurrences(of: #"\s+[-–—]\s+"#, with: "\n", options: .regularExpression)
            .components(separatedBy: "\n")
        // Quando o banco diz quem é ("DES: ANA", "REM  ANA", "REMET.EMPRESA"), esse pedaço vence.
        let identificados = pedacos.filter { $0.range(of: prefixoDePessoa, options: opcoes) != nil }
        for pedaco in identificados + pedacos {
            let limpo = limpar(pedaco)
            if limpo.contains(where: \.isLetter) { return capitalizar(limpo) }
        }
        return capitalizar(original)
    }

    private static let opcoes: String.CompareOptions = [.regularExpression, .caseInsensitive]

    /// O Bradesco manda com dois pontos, com ponto ou só com dois espaços.
    private static let prefixoDePessoa =
        #"^\s*(DES(T|TINO)?|REM(ET|ETENTE)?|FAV(ORECIDO)?)(\s*[:.]\s*|\s{2,})"#

    /// Aplicadas em ordem. Todas ignoram maiúsculas e minúsculas.
    private static let remocoes: [String] = [
        // Número do documento
        #"\bDOC(TO|UMENTO)?\b\s*[:.]?\s*\d+.*$"#,
        prefixoDePessoa,
        // Operação no começo
        #"^(TRANSF\.AUT|PAGTO ELETRON|TED-TRANSF).*$"#,
        #"^(PIX|TED|DOC|TRANSF(ER[EÊ]NCIA)?)\b(\s+(ENVIAD[OA]|RECEBID[OA]|PIX|TED|DOC|QR\s?CODE|EST[AÁ]TICO|DIN[AÂ]MICO))*"#,
        #"^(COMPRA|PAGAMENTO|PAGTO|PGTO)\b(\s+(COM|NO|DE|CART[AÃ]O|D[EÉ]BITO|CR[EÉ]DITO|VISA|MASTER(CARD)?|ELO|ONLINE|APROVADA|PIX|BOLETO|CONTA))*(?=\s|:|$)"#,
        // Intermediários: "PAG*", "MP *", "MERCADOPAGO*"
        #"^\s*(PAG|PG|MP|EC|IFD|MERCADO\s?PAGO|PAGSEGURO|PICPAY|SUMUP)\s*\*\s*"#,
        // "PIX PARA ANA", "PIX DE ANA"
        #"^\s*(PARA|DE)\s+"#,
        // Loja, filial, datas, parcelas e números longos
        #"\b(LJ|LOJA|FILIAL|FL)\.?\s*\d+\b"#,
        #"\b\d{1,2}/\d{1,2}(/\d{2,4})?\b"#,
        #"\b\d{4,}\b"#,
    ]

    private static func limpar(_ texto: String) -> String {
        var resultado = texto.trimmingCharacters(in: .whitespaces)
        for padrao in remocoes {
            resultado = resultado
                .replacingOccurrences(of: padrao, with: " ", options: opcoes)
                .trimmingCharacters(in: .whitespaces)
        }
        return resultado
            .replacingOccurrences(of: #"\s+"#, with: " ", options: .regularExpression)
            .trimmingCharacters(in: CharacterSet(charactersIn: " -–—:*.,/"))
    }

    private static let particulas: Set<String> = ["de", "da", "do", "das", "dos", "e"]

    /// "ANA DE SOUZA" → "Ana de Souza". Nomes que já misturam maiúsculas ("iFood") ficam como estão.
    private static func capitalizar(_ nome: String) -> String {
        guard nome == nome.uppercased() || nome == nome.lowercased() else { return nome }
        return nome.lowercased()
            .split(separator: " ")
            .enumerated()
            .map { indice, palavra in
                indice > 0 && particulas.contains(String(palavra))
                    ? String(palavra)
                    : palavra.prefix(1).uppercased() + palavra.dropFirst()
            }
            .joined(separator: " ")
    }
}
