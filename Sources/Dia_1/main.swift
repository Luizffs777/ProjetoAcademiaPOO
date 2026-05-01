import Foundation



enum NivelExperiencia {
    case iniciante, intermediario, avancado
}

enum CategoriaAula {
    case musculacao, spinning, yoga, funcional, luta
}

enum StatusMatricula {
    case ativa, suspensa, cancelada, inadimplente
}



struct Plano {
    let nome: String
    private(set) var valorMensalidade: Double
    let incluiPersonalTrainer: Bool
    let limiteAulasColetivas: Int
    let duracaoMeses: Int

    mutating func reajustar(porcentagem: Double) {
        valorMensalidade *= (1 + porcentagem / 100)
    }
}



enum CatalogoDePlanos {
    static let mensal = Plano(nome: "Mensal", valorMensalidade: 99.9, incluiPersonalTrainer: false, limiteAulasColetivas: 8, duracaoMeses: 1)
    static let trimestral = Plano(nome: "Trimestral", valorMensalidade: 84.9, incluiPersonalTrainer: false, limiteAulasColetivas: 12, duracaoMeses: 3)
    static let anual = Plano(nome: "Anual", valorMensalidade: 69.9, incluiPersonalTrainer: true, limiteAulasColetivas: Int.max, duracaoMeses: 12)
}



class Pessoa: CustomStringConvertible {
    let id: UUID
    let nome: String
    let email: String

    init(nome: String, email: String) {
        self.id = UUID()
        self.nome = nome
        self.email = email
    }

    var description: String {
        return "\(nome) | \(email)"
    }
}



class Aluno: Pessoa {
    let matricula: String
    private(set) var plano: Plano
    private(set) var nivel: NivelExperiencia
    private(set) var status: StatusMatricula = .ativa

    init(nome: String, email: String, matricula: String,
         plano: Plano, nivel: NivelExperiencia) {

        self.matricula = matricula
        self.plano = plano
        self.nivel = nivel
        super.init(nome: nome, email: email)
    }

    func atualizarPlano(_ novoPlano: Plano) {
        plano = novoPlano
        print("Plano atualizado para \(novoPlano.nome)")
    }

    func atualizarNivel(_ novoNivel: NivelExperiencia) {
        nivel = novoNivel
        print("Nível atualizado para \(novoNivel)")
    }

    func atualizarStatus(_ novoStatus: StatusMatricula) {
        status = novoStatus
        print("Status atualizado para \(novoStatus)")
    }

    override var description: String {
        return "Aluno: \(nome) | Matrícula: \(matricula) | Plano: \(plano.nome) | Nível: \(nivel) | Status: \(status)"
    }
}



class Instrutor: Pessoa {
    let especialidade: CategoriaAula

    init(nome: String, email: String, especialidade: CategoriaAula) {
        self.especialidade = especialidade
        super.init(nome: nome, email: email)
    }

    override var description: String {
        return "Instrutor: \(nome) | Especialidade: \(especialidade)"
    }
}


enum BancoInstrutores {

    private(set) static var todos: [Instrutor] = [
        Instrutor(nome: "Carlos", email: "carlos@academia.com", especialidade: .musculacao),
        Instrutor(nome: "Maria", email: "maria@academia.com", especialidade: .yoga)
    ]

    
    static func adicionar(_ instrutor: Instrutor) {

        if todos.contains(where: { $0.email == instrutor.email }) {
            print("Instrutor com esse email já existe")
            return
        }

        todos.append(instrutor)
        print("Instrutor adicionado: \(instrutor.nome)")
    }

 
    static func remover(email: String) {

        if let index = todos.firstIndex(where: { $0.email == email }) {
            let removido = todos.remove(at: index)
            print("Instrutor removido: \(removido.nome)")
        } else {
            print("Instrutor não encontrado")
        }
    }


    static func listar() {
        print("\n=== INSTRUTORES ===")
        for instrutor in todos {
            print(instrutor)
        }
    }
}


//  TESTES


let aluno = Aluno(
    nome: "Luiz",
    email: "luiz@email.com",
    matricula: "001",
    plano: CatalogoDePlanos.mensal,
    nivel: .iniciante
)

print(aluno)

aluno.atualizarPlano(CatalogoDePlanos.anual)
aluno.atualizarNivel(.intermediario)

print(aluno)



BancoInstrutores.listar()

let novoInstrutor = Instrutor(
    nome: "João",
    email: "joao@academia.com",
    especialidade: .luta
)

BancoInstrutores.adicionar(novoInstrutor)
BancoInstrutores.listar()

BancoInstrutores.remover(email: "maria@academia.com")
BancoInstrutores.listar()