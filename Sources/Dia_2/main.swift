import Foundation

// ============================================================
// MARK: - ENUMS
// ============================================================

enum NivelExperiencia {
    case iniciante, intermediario, avancado
}

enum CategoriaAula {
    case musculacao, spinning, yoga, funcional, luta
}

enum StatusMatricula {
    case ativa, suspensa, cancelada, inadimplente
}

enum StatusEquipamento {
    case funcionando, defeituoso
}

enum StatusReparo {
    case realizado, falhou
}

// ============================================================
// MARK: - PLANO
// ============================================================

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

// ============================================================
// MARK: - PESSOA
// ============================================================

class Pessoa: CustomStringConvertible {
    let nome: String

    init(nome: String) {
        self.nome = nome
    }

    var description: String {
        return nome
    }
}

// ============================================================
// MARK: - INSTRUTOR
// ============================================================

class Instrutor: Pessoa {
    let especialidade: CategoriaAula

    init(nome: String, especialidade: CategoriaAula) {
        self.especialidade = especialidade
        super.init(nome: nome)
    }

    override var description: String {
        return "Instrutor: \(nome) | Especialidade: \(especialidade)"
    }
}

// ============================================================
// MARK: - ALUNO
// ============================================================

class Aluno: Pessoa {
    let matricula: String

    private(set) var plano: Plano
    private(set) var nivel: NivelExperiencia
    private(set) var status: StatusMatricula = .ativa

    private(set) var aulaAtual: TurmaColetiva?

    init(nome: String,
         matricula: String,
         plano: Plano,
         nivel: NivelExperiencia) {

        self.matricula = matricula
        self.plano = plano
        self.nivel = nivel
        super.init(nome: nome)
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

    // ============================================================
    // INSCRIÇÃO INTELIGENTE
    // ============================================================

    func inscreverEm(aula: TurmaColetiva) {

        if let atual = aulaAtual {
            print("\n\(nome) tentou se inscrever na aula de \(aula.nome) porém já está inscrito na aula de \(atual.nome).")
            print("Deseja trocar de aula? (simulado: trocando automaticamente)")

            trocarAula(novaAula: aula)
            return
        }

        aula.inscrever(aluno: self)
        aulaAtual = aula
    }

    func trocarAula(novaAula: TurmaColetiva) {

        if let antiga = aulaAtual {
            antiga.remover(aluno: self)
        }

        novaAula.inscrever(aluno: self)
        aulaAtual = novaAula

        print("\n\(nome) trocou de aula com sucesso para \(novaAula.nome)")
    }

    override var description: String {
        return "Aluno: \(nome) | Plano: \(plano.nome) | Nível: \(nivel) | Status: \(status)"
    }
}

// ============================================================
// MARK: - BANCO DE INSTRUTORES
// ============================================================

enum BancoInstrutores {

    private(set) static var todos: [Instrutor] = [
        Instrutor(nome: "Carlos", especialidade: .musculacao),
        Instrutor(nome: "Maria", especialidade: .yoga)
    ]

    static func adicionar(_ instrutor: Instrutor) {
        if todos.contains(where: { $0.nome == instrutor.nome }) {
            print("Instrutor já existe")
            return
        }
        todos.append(instrutor)
        print("Instrutor adicionado: \(instrutor.nome)")
    }

    static func remover(nome: String) {
        if let index = todos.firstIndex(where: { $0.nome == nome }) {
            let removido = todos.remove(at: index)
            print("Instrutor removido: \(removido.nome)")
        }
    }

    static func listar() {
        print("\n=== INSTRUTORES ===")
        for i in todos {
            print(i)
        }
    }
}

// ============================================================
// MARK: - MANUTENÇÃO
// ============================================================

struct RegistroReparo {
    let data: Date
    let status: StatusReparo
}

protocol Manutenivel {
    var nomeItem: String { get }
    var historico: [RegistroReparo] { get }
    func realizarReparo(data: Date) -> StatusReparo
}

class Equipamento: Manutenivel {

    let nomeItem: String
    private(set) var historico: [RegistroReparo] = []
    var status: StatusEquipamento

    init(nome: String, status: StatusEquipamento) {
        self.nomeItem = nome
        self.status = status
    }

    func realizarReparo(data: Date) -> StatusReparo {

        let resultado: StatusReparo =
            (status == .defeituoso) ? .falhou : .realizado

        historico.append(RegistroReparo(data: data, status: resultado))
        return resultado
    }
}

// ============================================================
// MARK: - AULA (PROTOCOLO)
// ============================================================

protocol Aula {
    var nome: String { get }
    var instrutor: Instrutor { get }
    var categoria: CategoriaAula { get }
    var descricao: String { get }
}

// ============================================================
// MARK: - TURMA COLETIVA
// ============================================================

class TurmaColetiva: Aula {
    let nome: String
    let instrutor: Instrutor
    let categoria: CategoriaAula
    let descricao: String

    private(set) var alunos: [Aluno] = []

    init(nome: String,
         instrutor: Instrutor,
         categoria: CategoriaAula,
         descricao: String) {

        self.nome = nome
        self.instrutor = instrutor
        self.categoria = categoria
        self.descricao = descricao
    }

    func inscrever(aluno: Aluno) {

        if alunos.contains(where: { $0.matricula == aluno.matricula }) {
            print("\n\(aluno.nome) já está nessa aula")
            return
        }

        alunos.append(aluno)
        print("\n\(aluno.nome) inscrito na aula de \(nome)")
    }

    func remover(aluno: Aluno) {
        alunos.removeAll { $0.matricula == aluno.matricula }
        print("\n\(aluno.nome) removido da aula de \(nome)")
    }
}

// ============================================================
// MARK: - TREINO PERSONAL
// ============================================================

class TreinoPersonal: Aula {
    let nome: String
    let instrutor: Instrutor
    let categoria: CategoriaAula
    let descricao: String
    let aluno: Aluno

    init(nome: String,
         instrutor: Instrutor,
         categoria: CategoriaAula,
         descricao: String,
         aluno: Aluno) {

        self.nome = nome
        self.instrutor = instrutor
        self.categoria = categoria
        self.descricao = descricao
        self.aluno = aluno

        print("\n\(aluno.nome) contratou Personal \(instrutor.nome) para aulas pessoais.")
    }
}


//TESTES
print("\n=== TESTE MANUTENÇÃO ===")

let esteira = Equipamento(nome: "Esteira", status: .defeituoso) 
let bike = Equipamento(nome: "Bike", status: .funcionando) 
let legPress = Equipamento(nome: "Leg Press", status: .funcionando) 
let supino = Equipamento(nome: "Supino", status: .defeituoso) 
let pulley = Equipamento(nome: "Pulley", status: .funcionando) 
let equipamentos = [esteira, bike, legPress, supino, pulley] 

for eq in equipamentos { let resultado = eq.realizarReparo(data: Date()) 
print("\n \(eq.nomeItem): \(resultado)") } 
print("\nHistórico da Esteira:") 
for registro in esteira.historico { print(registro) }

let instrutorYoga = Instrutor(nome: "Carlos", especialidade: .yoga)
let instrutorPilates = Instrutor(nome: "Diego", especialidade: .funcional)

let aluno = Aluno(
    nome: "Luiz",
    matricula: "001",
    plano: CatalogoDePlanos.mensal,
    nivel: .iniciante
)

print("\n \(aluno)")

let aulaYoga = TurmaColetiva(
    nome: "Yoga",
    instrutor: instrutorYoga,
    categoria: .yoga,
    descricao: "Aula de Yoga"
)

let aulaPilates = TurmaColetiva(
    nome: "Pilates",
    instrutor: instrutorPilates,
    categoria: .funcional,
    descricao: "Aula de Pilates"
)

aluno.inscreverEm(aula: aulaPilates)
aluno.inscreverEm(aula: aulaYoga)

let aluno2 = Aluno(
    nome: "Ana",
    matricula: "002",
    plano: CatalogoDePlanos.anual,
    nivel: .intermediario
)

let personal = TreinoPersonal(
    nome: "Treino VIP",
    instrutor: instrutorPilates,
    categoria: .funcional,
    descricao: "Treino individual",
    aluno: aluno2
)


