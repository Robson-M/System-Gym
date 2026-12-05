class Payment < ApplicationRecord
    include PlanStatus
    belongs_to :student
    belongs_to :plan

    before_save :calculate
    validate :zero_day_condition, on: :create

    def last_payment
        student.payments.order(created_at: :desc).first
    end

    def due_date_active
        return "Pendente" unless last_payment&.due_date
        last_payment.due_date >= Date.current ? "Ativo" : "Pendente"
    end

    def days_until_expiration
        return 0 unless last_payment&.due_date
        (last_payment.due_date - Date.current).to_i
    end

    def name_plan_used
        return "----" if last_payment&.name_plan_payment == nil
        last_payment&.name_plan_payment
    end

    private

    def calculate
        plan = Plan.find(plan_id)
        self.name_plan_payment = plan.name_plan
        self.amount = plan.price
        self.due_date = Date.current + plan.duration_days.days
        self.paid_at = Date.current
    end

    def zero_day_condition
        return unless last_payment.present?
        return unless last_payment.due_date.present?

        if last_payment.due_date > Date.current
            errors.add(:base, "Novo pagamento só pode ser feito após o vencimento. Faltam #{days_until_expiration} dia(s).")
        end
    end
end
