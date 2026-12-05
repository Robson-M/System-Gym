require "rails_helper"

RSpec.describe "Alunos", type: :request do
  let(:user) { create(:user) }
  let!(:plan) { create(:plan, name_plan: "Mensal", price: 100, duration_days: 30) }

  let(:valid_params) do
    {
      student: {
        name_student: "Maria Souza",
        cpf_student: "11122233344",
        phone: "11999998888",
        email_student: "maria@email.com",
        birth_date: "1995-05-10",
        plan_id: plan.id
      },
      payment_method: "Pix"
    }
  end

  before { sign_in user }

  describe "listagem" do
    it "mostra os alunos" do
      create(:student, name_student: "Joao Lima", plan: plan)

      get students_path

      expect(response).to have_http_status(:ok)
      expect(response.body).to include("Joao Lima")
    end

    it "filtra pela busca" do
      create(:student, name_student: "Joao Lima", plan: plan)
      create(:student, name_student: "Ana Paula", plan: plan)

      get students_path, params: { q: "ana" }

      # Olha só a tabela de resultados: o sino do topo também lista os alunos novos do dia.
      results = response.body[/<turbo-frame id="search_results".*<\/turbo-frame>/m]

      expect(results).to include("Ana Paula")
      expect(results).not_to include("Joao Lima")
    end
  end

  describe "cadastro" do
    it "abre o formulário" do
      get new_student_path

      expect(response).to have_http_status(:ok)
    end

    it "cria o aluno junto com o primeiro pagamento" do
      expect { post students_path, params: valid_params }
        .to change(Student, :count).by(1)
        .and change(Payment, :count).by(1)

      student = Student.last
      payment = student.payments.last

      expect(response).to redirect_to(student_path(student))
      expect(student.status).to be(true)
      expect(payment.amount).to eq(100)
      expect(payment.payment_method).to eq("Pix")
      expect(payment.due_date).to eq(Date.current + 30)
    end

    it "não cria nada se o aluno for inválido" do
      invalid = valid_params.deep_merge(student: { cpf_student: "" })

      expect { post students_path, params: invalid }
        .to not_change(Student, :count)
        .and not_change(Payment, :count)

      expect(response).to have_http_status(:unprocessable_entity)
    end

    # Simula uma falha no pagamento para provar que o aluno também não fica salvo.
    it "não deixa o aluno salvo se o pagamento falhar (transação)" do
      allow_any_instance_of(Payment).to receive(:valid?).and_return(false)

      expect { post students_path, params: valid_params }
        .to not_change(Student, :count)
        .and not_change(Payment, :count)

      expect(response).to have_http_status(:unprocessable_entity)
    end

    it "não cria aluno com plano inativo" do
      inactive = create(:plan, active: false)

      expect { post students_path, params: valid_params.deep_merge(student: { plan_id: inactive.id }) }
        .not_to change(Student, :count)
    end
  end

  describe "detalhes, edição e remoção" do
    let!(:student) { create(:student, name_student: "Joao Lima", phone: "11988887777", plan: plan) }

    it "mostra os detalhes" do
      get student_path(student)

      expect(response).to have_http_status(:ok)
      expect(response.body).to include("Joao Lima")
    end

    it "abre a edição" do
      get edit_student_path(student)

      expect(response).to have_http_status(:ok)
    end

    it "atualiza o aluno" do
      patch student_path(student), params: { student: { name_student: "Joao Lima Atualizado" } }

      expect(response).to redirect_to(student_path(student))
      expect(student.reload.name_student).to eq("Joao Lima Atualizado")
    end

    it "não atualiza com telefone inválido" do
      patch student_path(student), params: { student: { phone: "123" } }

      expect(response).to have_http_status(:unprocessable_entity)
      expect(student.reload.phone).to eq("11988887777")
    end

    it "remove o aluno e os pagamentos dele" do
      create(:payment, student: student, plan: plan)

      expect { delete student_path(student) }
        .to change(Student, :count).by(-1)
        .and change(Payment, :count).by(-1)

      expect(response).to redirect_to(students_path)
    end
  end
end
