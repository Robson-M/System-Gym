require "rails_helper"

RSpec.describe "Pagamentos", type: :request do
  let(:user) { create(:user) }
  let!(:plan) { create(:plan, name_plan: "Mensal", price: 100, duration_days: 30) }
  let!(:student) { create(:student, plan: plan) }

  before { sign_in user }

  # Cria um pagamento "no passado", do jeito que o sistema faria naquele dia,
  # para que o vencimento (pago + 30 dias) caia na data desejada.
  def payment_due_on(date)
    travel_to(date - plan.duration_days) { create(:payment, student: student, plan: plan) }
  end

  it "lista os pagamentos do aluno" do
    payment_due_on(Date.current + 10)

    get student_payments_path(student)

    expect(response).to have_http_status(:ok)
  end

  it "registra um pagamento quando o anterior já venceu" do
    payment_due_on(Date.current - 1)

    expect {
      post student_payments_path(student), params: { payment: { plan_id: plan.id, payment_method: "Dinheiro" } }
    }.to change(student.payments, :count).by(1)

    expect(response).to redirect_to(student_payments_path(student))

    new_payment = student.payments.order(:created_at).last
    expect(new_payment.amount).to eq(100)
    expect(new_payment.due_date).to eq(Date.current + 30)
    expect(new_payment.name_plan_payment).to eq("Mensal")
  end

  it "registra o primeiro pagamento de um aluno sem pagamentos" do
    expect {
      post student_payments_path(student), params: { payment: { plan_id: plan.id, payment_method: "Pix" } }
    }.to change(Payment, :count).by(1)
  end

  it "não registra pagamento enquanto o plano ainda está ativo" do
    payment_due_on(Date.current + 5)

    expect {
      post student_payments_path(student), params: { payment: { plan_id: plan.id, payment_method: "Pix" } }
    }.not_to change(Payment, :count)

    expect(response).to have_http_status(:unprocessable_entity)
  end

  it "não registra pagamento sem plano" do
    expect {
      post student_payments_path(student), params: { payment: { plan_id: "", payment_method: "Pix" } }
    }.not_to change(Payment, :count)

    expect(response).to have_http_status(:unprocessable_entity)
  end

  it "exclui um pagamento" do
    payment = payment_due_on(Date.current + 5)

    expect { delete student_payment_path(student, payment) }.to change(Payment, :count).by(-1)

    expect(response).to redirect_to(student_payments_path(student))
  end

  describe "regra de aluno ativo (mesma em todo o sistema)" do
    it "no dia do vencimento o aluno ainda está ativo" do
      payment = payment_due_on(Date.current)
      student.refresh_status!

      expect(payment.due_date_active).to eq("Ativo")
      expect(student.reload.status_student).to eq("Ativo")
    end

    it "um dia depois do vencimento o aluno fica pendente" do
      payment = payment_due_on(Date.current - 1)
      student.refresh_status!

      expect(payment.due_date_active).to eq("Pendente")
      expect(student.reload.status_student).to eq("Pendente")
    end
  end
end
