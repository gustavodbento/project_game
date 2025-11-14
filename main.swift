//
//  main.swift
//  Lesson05
//
//  Created by GUSTAVO DELMINDO BENTO on 14/11/25.
//

import Foundation

struct Personagem {
    var nome: String
    var vida: Int
    var vidaMax: Int
    var ataque: Int
    var defesa: Int
    var falaEntrada: String
    var falaDerrota: String
}

struct Item {
    var nome: String
    var efeito: (inout Personagem) -> Void
}

func calcularDano(atacante: Personagem, defensor: inout Personagem) {
    let danoBase = atacante.ataque - defensor.defesa
    let dano = max(1, danoBase + Int.random(in: -1...2))
    defensor.vida = max(0, defensor.vida - dano)
}

func turnoDoJogador(jogador: inout Personagem, inimigo: inout Personagem, inventario: inout [Item]) {
    print("1 - Atacar")
    print("2 - Usar item")
    print("3 - Defender (+2 defesa por 1 turno)")

    if let escolha = readLine() {
        switch escolha {
        case "1":
            calcularDano(atacante: jogador, defensor: &inimigo)
        case "2":
            if inventario.isEmpty {
                print("Inventário vazio.")
                return
            }
            for (i, item) in inventario.enumerated() {
                print("\(i) - \(item.nome)")
            }
            if let opc = readLine(), let idx = Int(opc), idx < inventario.count {
                inventario[idx].efeito(&jogador)
                inventario.remove(at: idx)
            }
        case "3":
            jogador.defesa += 2
            calcularDano(atacante: inimigo, defensor: &jogador)
            jogador.defesa -= 2
            return
        default:
            print("Opção inválida.")
        }
    }
}

func turnoDoInimigo(inimigo: Personagem, jogador: inout Personagem) {
    calcularDano(atacante: inimigo, defensor: &jogador)
}


// PERSONAGEM DO JOGADOR
var jogador = Personagem(
    nome: "Herói",
    vida: 50,
    vidaMax: 50,
    ataque: 12,
    defesa: 4,
    falaEntrada: "Estou pronto.",
    falaDerrota: "Não… acabei aqui."
)

let pocaoCura = Item(nome: "Poção de Cura") { personagem in
    personagem.vida = min(personagem.vidaMax, personagem.vida + 20)
}

var inventario: [Item] = [pocaoCura]

// INIMIGOS COM DIÁLOGO
var inimigos = [
    Personagem(
        nome: "Goblin",
        vida: 30,
        vidaMax: 30,
        ataque: 7,
        defesa: 2,
        falaEntrada: "Hehehe… comida fresca!",
        falaDerrota: "Não pode ser… eu perdi?"
    ),
    Personagem(
        nome: "Lobo Sombrio",
        vida: 40,
        vidaMax: 40,
        ataque: 10,
        defesa: 3,
        falaEntrada: "Grrrr… você entrou no meu território.",
        falaDerrota: "A alcateia… vai lembrar…"
    ),
    Personagem(
        nome: "Orc Guerreiro",
        vida: 60,
        vidaMax: 60,
        ataque: 14,
        defesa: 4,
        falaEntrada: "Você não passa por mim!",
        falaDerrota: "Derrotado… por um mortal?"
    )
]

print("\nO Herói desperta na floresta.\n")
print("Herói: \(jogador.falaEntrada)\n")

for var inimigo in inimigos {

    print("Ao avançar, surge \(inimigo.nome).")
    print("\(inimigo.nome): \(inimigo.falaEntrada)\n")

    while jogador.vida > 0 && inimigo.vida > 0 {
        print("\nVida do Herói: \(jogador.vida) | Vida de \(inimigo.nome): \(inimigo.vida)")
        turnoDoJogador(jogador: &jogador, inimigo: &inimigo, inventario: &inventario)
        if inimigo.vida <= 0 { break }
        turnoDoInimigo(inimigo: inimigo, jogador: &jogador)
    }

    if jogador.vida <= 0 {
        print("\nHerói: \(jogador.falaDerrota)")
        print("Fim da jornada.")
        break
    }

    print("\n\(inimigo.nome): \(inimigo.falaDerrota)\n")
    print("Vitória!\nVocê encontra uma poção de cura.\n")
    inventario.append(pocaoCura)
}

if jogador.vida > 0 {
    print("Depois de superar todos os inimigos, o Herói avista uma estrada iluminada mais à frente.")
    print("A jornada continua…")
}
