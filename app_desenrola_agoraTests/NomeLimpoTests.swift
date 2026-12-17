import Testing
@testable import app_desenrola_agora

@MainActor
struct NomeLimpoTests {
    @Test(arguments: [
        ("COMPRA CARTAO VISA - SUPERLAR LJ 08 - DOCTO: 500139", "Superlar"),
        ("PIX ENVIADO - DES: ANA SOUZA 12/05", "Ana Souza"),
        ("PIX ENVIADO - DES: ANA S...", "Ana S"),
        ("PIX ENVIADO MARIA DE LOURDES", "Maria de Lourdes"),
        ("TED RECEBIDA - REM: EMPRESA XYZ", "Empresa Xyz"),
        // Formatos reais do extrato (nomes inventados)
        ("PIX ENVIADO - DES  ANA SOUZA LIMA        12/05 - DOCTO: 1234567", "Ana Souza Lima"),
        ("PIX RECEBIDO - REM  Bia Lima 12/05 - DOCTO: 123456", "Bia Lima"),
        ("PIX QR CODE ESTATICO - DES  ENERGIA SAO PAULO 12/05 - DOCTO: 1234567", "Energia Sao Paulo"),
        ("PIX QR CODE DINAMICO - DES: 99 FOOD 12/05 - DOCTO: 1234567", "99 Food"),
        ("TED-TRANSF ELET DISPON - REMET.EMPRESA XYZ - DOCTO: 1234567", "Empresa Xyz"),
        ("TRANSF.AUT.C/C P/POUP. - ANA SOUZA - DOCTO: 1234567", "Ana Souza"),
        ("DEV SEG BLOQ CAUTELAR - DES  ANA SOUZA 12/05 - DOCTO: 1234567", "Ana Souza"),
        ("SAQUE DINHEIRO BANCO 24H - 12345678     12345678 - DOCTO: 123456", "Saque Dinheiro Banco 24h"),
        ("REMEDIO BARATO", "Remedio Barato"),
        ("Pag*iFood - São Paulo", "iFood"),
        ("NETFLIX.COM", "Netflix.com"),
        ("SPOTIFY", "Spotify"),
        ("COMPRA PARCELADA", "Parcelada"),
        ("DOCES DA VOVO", "Doces da Vovo"),
        ("PIXEL STORE", "Pixel Store"),
        ("99 POP", "99 Pop"),
        // Sem nome nenhum: melhor a descrição do que nada
        ("PIX ENVIADO", "Pix Enviado"),
        ("500139", "500139"),
        ("  ", "Sem descrição"),
    ])
    func extrai(descricao: String, esperado: String) {
        #expect(NomeLimpo.extrair(de: descricao) == esperado)
    }

    @Test func prefereONomeDoFavorecido() {
        #expect(NomeLimpo.de(transacao(1, nil, loja: "PIX 123", nome: "Imobiliária Lar")) == "Imobiliária Lar")
    }

    @Test func limpaQuandoOServidorRepeteADescricao() {
        let texto = "COMPRA CARTAO VISA - SUPERLAR LJ 08 - DOCTO: 500139"
        #expect(NomeLimpo.de(transacao(1, nil, loja: texto, nome: texto)) == "Superlar")
    }
}
