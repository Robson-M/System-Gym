class Plan < ApplicationRecord
    # Não deixa excluir um plano que ainda tem alunos ou pagamentos
    has_many :students, dependent: :restrict_with_error
    has_many :payments, dependent: :restrict_with_error

    DURATION_NAMES = {
        1 => "Diário",
        30 => "Mensal",
        90 => "Trimestral",
        180 => "Semestral",
        365 => "Anual"
    }.freeze

    def formatted_duration
        DURATION_NAMES.fetch(duration_days) { "#{duration_days} Dia(s)" }
    end

    def formatted_active
        if active
            "Ativo"
        else
            "Inativo"
        end
    end

    validates :name_plan, presence: true, uniqueness: true
    validates :duration_days, presence: true
    validates :price, presence: true
    validates :price, numericality: { greater_than_or_equal_to: 0 }, allow_nil: true
end
