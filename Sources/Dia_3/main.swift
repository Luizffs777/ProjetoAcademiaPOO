import Foundation

enum NivelExperiencia: CustomStringConvertible {
    case iniciante, intermediario, avancado

    var description: String {
        switch self {
        case .iniciante: return "Iniciante"
        case .intermediario: return "Intermediário"
        case .avancado: return "Avançado"
        }
    }
}

enum CategoriaAula: CustomStringConvertible {
    case musculacao, spinning, yoga, funcional, luta

    var description: String {
        switch self {
        case .musculacao: return "Musculação"
        case .spinning: return "Spinning"
        case .yoga: return "Yoga"
        case .funcional: return "Funcional"
        case .luta: return "Luta"
        }
    }
}

enum StatusMatricula: CustomStringConvertible {
    case ativa, suspensa, cancelada, inadimplente

    var description: String {
        switch self {
        case .ativa: return "Ativa"
        case .suspensa: return "Suspensa"
        case .cancelada: return "Cancelada"
        case .inadimplente: return "Inadimplente"
        }
    }
}

enum StatusEquipamento {
    case funcionando, defeituoso
}

enum StatusReparo: CustomStringConvertible {
    case realizado, falhou

    var description: String {
        switch self {
        case .realizado: return "Realizado"
        case .falhou: return "Falhou"
        }
    }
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
    static let mensal = Plano(
        nome: "Mensal",
        valorMensalidade: 99.9,
        incluiPersonalTrainer: false,
        limiteAulasColetivas: 8,
        duracaoMeses: 1
    )
    static let trimestral = Plano(
        nome: "Trimestral",
        valorMensalidade: 84.9,
        incluiPersonalTrainer: false,
        limiteAulasColetivas: 12,
        duracaoMeses: 3
    )
    static let anual = Plano(
        nome: "Anual",
        valorMensalidade: 69.9,
        incluiPersonalTrainer: true,
        limiteAulasColetivas: Int.max,
        duracaoMeses: 12
    )
}


class Pessoa: CustomStringConvertible {
    let nome: String

    init(nome: String) {
        self.nome = nome
    }

    var description: String { nome }
}


class Instrutor: Pessoa {
    let especialidade: CategoriaAula

    init(nome: String, especialidade: CategoriaAula) {
        self.especialidade = especialidade
        super.init(nome: nome)
    }

    override var description: String {
        "Instrutor: \(nome) | Especialidade: \(especialidade)"
    }
}


class Aluno: Pessoa {
    let matricula: String
    let email: String

    private(set) var plano: Plano
    private(set) var nivel: NivelExperiencia
    private(set) var status: StatusMatricula = .ativa

  
    private(set) var aulaAtual: TurmaColetiva?

   
    private(set) var personalTrainer: TreinoPersonal?

    init(nome: String,
         matricula: String,
         email: String,
         plano: Plano,
         nivel: NivelExperiencia) {

        self.matricula = matricula
        self.email = email
        self.plano = plano
        self.nivel = nivel
        super.init(nome: nome)
    }

    func atualizarPlano(_ novoPlano: Plano) {
        plano = novoPlano
        print("Plano de \(nome) atualizado para \(novoPlano.nome)")
    }

    func atualizarNivel(_ novoNivel: NivelExperiencia) {
        nivel = novoNivel
        print("Nível de \(nome) atualizado para \(novoNivel)")
    }

    func atualizarStatus(_ novoStatus: StatusMatricula) {
        status = novoStatus
        print("Status de \(nome) atualizado para \(novoStatus)")
    }


    func inscreverEm(aula: TurmaColetiva) {
        if let atual = aulaAtual {
            print("\n \(nome) já está inscrito na aula de \(atual.nome). Trocando automaticamente...")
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
        print("\(nome) trocou de aula com sucesso para \(novaAula.nome)")
    }

    func atribuirPersonal(_ treino: TreinoPersonal) {
        personalTrainer = treino
    }


    override var description: String {
        var linhas: [String] = []
        linhas.append("   Aluno: \(nome) | Matrícula: \(matricula) | Email: \(email)")
        linhas.append("   Plano: \(plano.nome) | Nível: \(nivel) | Status: \(status)")

        if let aula = aulaAtual {
            linhas.append("Aula: \(aula.nome) | Instrutor: \(aula.instrutor.nome) (\(aula.categoria))")
        } else {
            linhas.append("Aula: Nenhuma aula agendada")
        }

        if let pt = personalTrainer {
            linhas.append("Personal: \(pt.instrutor.nome) | Treino: \(pt.nome) (\(pt.categoria))")
        }

        return linhas.joined(separator: "\n")
    }
}


enum BancoInstrutores {

    private(set) static var todos: [Instrutor] = [
        Instrutor(nome: "Carlos", especialidade: .musculacao),
        Instrutor(nome: "Maria", especialidade: .yoga)
    ]

    static func adicionar(_ instrutor: Instrutor) {
        guard !todos.contains(where: { $0.nome == instrutor.nome }) else {
            print("Instrutor '\(instrutor.nome)' já existe.")
            return
        }
        todos.append(instrutor)
        print("Instrutor adicionado: \(instrutor.nome)")
    }

    static func remover(nome: String) {
        if let index = todos.firstIndex(where: { $0.nome == nome }) {
            let removido = todos.remove(at: index)
            print("Instrutor removido: \(removido.nome)")
        } else {
            print("Instrutor '\(nome)' não encontrado.")
        }
    }

    static func listar() {
        print("\n=== INSTRUTORES ===")
        todos.forEach { print($0) }
    }
}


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
        let resultado: StatusReparo = (status == .defeituoso) ? .falhou : .realizado
        historico.append(RegistroReparo(data: data, status: resultado))
        return resultado
    }
}


protocol Aula {
    var nome: String { get }
    var instrutor: Instrutor { get }
    var categoria: CategoriaAula { get }
    var descricao: String { get }
}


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
        guard !alunos.contains(where: { $0.matricula == aluno.matricula }) else {
            print("\(aluno.nome) já está inscrito na aula \(nome).")
            return
        }
        alunos.append(aluno)
        print("\(aluno.nome) inscrito na aula de \(nome)")
    }

    func remover(aluno: Aluno) {
        alunos.removeAll { $0.matricula == aluno.matricula }
        print("\(aluno.nome) removido da aula de \(nome)")
    }
}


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
    }
}


class GerenciadorAcademia {

    
    private var alunos: [String: Aluno] = [:]
    private var alunosPorEmail: [String: Aluno] = [:]
    private var turmas: [String: TurmaColetiva] = [:]
    private var equipamentos: [String: Equipamento] = [:]


    @discardableResult
    func cadastrarAluno(_ aluno: Aluno) -> Bool {
        if alunos[aluno.matricula] != nil {
            print("Matrícula '\(aluno.matricula)' já cadastrada. Operação cancelada.")
            return false
        }
        if alunosPorEmail[aluno.email] != nil {
            print("E-mail '\(aluno.email)' já cadastrado. Operação cancelada.")
            return false
        }
        alunos[aluno.matricula] = aluno
        alunosPorEmail[aluno.email] = aluno
        print("Aluno cadastrado: \(aluno.nome) | Matrícula: \(aluno.matricula)")
        return true
    }

    func buscarAluno(matricula: String) -> Aluno? {
        alunos[matricula]
    }

    func buscarAluno(email: String) -> Aluno? {
        alunosPorEmail[email]
    }

    func listarAlunos() {
        print("\n=== ALUNOS CADASTRADOS ===")
        if alunos.isEmpty {
            print("Nenhum aluno cadastrado.")
            return
        }
        alunos.values.sorted { $0.matricula < $1.matricula }.forEach {
            print("\n\($0)")
        }
    }


    @discardableResult
    func cadastrarTurma(_ turma: TurmaColetiva) -> Bool {
        if turmas[turma.nome] != nil {
            print("Turma '\(turma.nome)' já cadastrada.")
            return false
        }
        turmas[turma.nome] = turma
        print("Turma cadastrada: \(turma.nome) | Instrutor: \(turma.instrutor.nome)")
        return true
    }

    func buscarTurma(nome: String) -> TurmaColetiva? {
        turmas[nome]
    }


    @discardableResult
    func cadastrarEquipamento(_ eq: Equipamento) -> Bool {
        if equipamentos[eq.nomeItem] != nil {
            print("Equipamento '\(eq.nomeItem)' já cadastrado.")
            return false
        }
        equipamentos[eq.nomeItem] = eq
        return true
    }

    @discardableResult
    func executarManutencaoProgramada(data: Date = Date()) -> [Equipamento] {
        print("\n=== MANUTENÇÃO PROGRAMADA ===")
        var falhas: [Equipamento] = []

        for eq in equipamentos.values.sorted(by: { $0.nomeItem < $1.nomeItem }) {
            let resultado = eq.realizarReparo(data: data)
            print("  \(eq.nomeItem): \(resultado)")
            if resultado == .falhou {
                falhas.append(eq)
            }
        }

        print("\n--- Relatório de Falhas ---")
        if falhas.isEmpty {
            print("Nenhuma falha registrada.")
        } else {
            falhas.forEach { print("\($0.nomeItem) falhou no reparo.") }
        }

        return falhas
    }


    @discardableResult
    func agendarPersonal(aluno: Aluno,
                         instrutor: Instrutor,
                         nomeTreino: String,
                         categoria: CategoriaAula,
                         descricao: String) -> TreinoPersonal? {

        // Regra: apenas planos que incluem personal trainer
        guard aluno.plano.incluiPersonalTrainer else {
            print("O plano '\(aluno.plano.nome)' de \(aluno.nome) não inclui Personal Trainer.")
            print("   Faça upgrade para o plano Anual para liberar essa modalidade.")
            return nil
        }

        let treino = TreinoPersonal(
            nome: nomeTreino,
            instrutor: instrutor,
            categoria: categoria,
            descricao: descricao,
            aluno: aluno
        )
        aluno.atribuirPersonal(treino)
        print("Personal agendado! \(aluno.nome) → Instrutor \(instrutor.nome) (\(nomeTreino))")
        return treino
    }


    func relatorioGeral() {
        print("\n========================================")
        print("          RELATÓRIO GERAL DA ACADEMIA")
        print("========================================")
        print("Total de alunos: \(alunos.count)")
        print("Total de turmas: \(turmas.count)")
        print("Total de equipamentos: \(equipamentos.count)")
        listarAlunos()
        print("\n=== TURMAS ===")
        turmas.values.sorted { $0.nome < $1.nome }.forEach {
            print("\n  Turma: \($0.nome) | Instrutor: \($0.instrutor.nome) | Inscritos: \($0.alunos.count)")
        }
        print("========================================\n")
    }
}


//TESTES


print("\n=== INICIALIZANDO GERENCIADOR ===")
let academia = GerenciadorAcademia()


print("\n=== CADASTRO DE EQUIPAMENTOS ===")
let esteira  = Equipamento(nome: "Esteira",   status: .defeituoso)
let bike     = Equipamento(nome: "Bike",      status: .funcionando)
let legPress = Equipamento(nome: "Leg Press", status: .funcionando)
let supino   = Equipamento(nome: "Supino",    status: .defeituoso)
let pulley   = Equipamento(nome: "Pulley",    status: .funcionando)

[esteira, bike, legPress, supino, pulley].forEach { academia.cadastrarEquipamento($0) }


let falhas = academia.executarManutencaoProgramada()

print("\nHistórico da Esteira:")
esteira.historico.forEach { print("  Data: \($0.data) | Status: \($0.status)") }


print("\n=== INSTRUTORES ===")
let instrutorYoga    = Instrutor(nome: "Carlos", especialidade: .yoga)
let instrutorFuncional = Instrutor(nome: "Diego", especialidade: .funcional)
BancoInstrutores.adicionar(instrutorFuncional)
BancoInstrutores.listar()


print("\n=== CADASTRO DE TURMAS ===")
let aulaYoga    = TurmaColetiva(nome: "Yoga",    instrutor: instrutorYoga,     categoria: .yoga,     descricao: "Aula de Yoga")
let aulaPilates = TurmaColetiva(nome: "Pilates", instrutor: instrutorFuncional, categoria: .funcional, descricao: "Aula de Pilates")
academia.cadastrarTurma(aulaYoga)
academia.cadastrarTurma(aulaPilates)
academia.cadastrarTurma(aulaPilates) 


print("\n=== CADASTRO DE ALUNOS ===")
let aluno1 = Aluno(nome: "Luiz", matricula: "001", email: "luiz@email.com", plano: CatalogoDePlanos.mensal, nivel: .iniciante)
let aluno2 = Aluno(nome: "Ana",  matricula: "002", email: "ana@email.com",  plano: CatalogoDePlanos.anual,  nivel: .intermediario)

academia.cadastrarAluno(aluno1)
academia.cadastrarAluno(aluno2)


let duplicado = Aluno(nome: "Outro", matricula: "001", email: "outro@email.com", plano: CatalogoDePlanos.mensal, nivel: .iniciante)
academia.cadastrarAluno(duplicado)


let duplicadoEmail = Aluno(nome: "Outro2", matricula: "003", email: "luiz@email.com", plano: CatalogoDePlanos.mensal, nivel: .iniciante)
academia.cadastrarAluno(duplicadoEmail)


print("\n=== INSCRIÇÕES EM AULAS ===")
aluno1.inscreverEm(aula: aulaPilates)
aluno1.inscreverEm(aula: aulaYoga)   

aluno2.inscreverEm(aula: aulaYoga)


print("\n=== AGENDAMENTO DE PERSONAL TRAINER ===")


academia.agendarPersonal(
    aluno: aluno1,
    instrutor: instrutorFuncional,
    nomeTreino: "Treino Funcional VIP",
    categoria: .funcional,
    descricao: "Treino individual funcional"
)


academia.agendarPersonal(
    aluno: aluno2,
    instrutor: instrutorFuncional,
    nomeTreino: "Treino VIP",
    categoria: .funcional,
    descricao: "Treino individual completo"
)


print("\n=== SITUAÇÃO DOS ALUNOS ===")
print("\n\(aluno1)")
print("\n\(aluno2)")


academia.relatorioGeral()