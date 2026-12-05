require "rails_helper"

RSpec.describe "Planos", type: :request do
  let(:user) { create(:user) }
  let!(:plan) { create(:plan, name_plan: "Mensal", price: 100, duration_days: 30) }

  before { sign_in user }

  it "lista os planos" do
    get plans_path

    expect(response).to have_http_status(:ok)
    expect(response.body).to include("Mensal")
  end

  it "abre o formulário de novo plano" do
    get new_plan_path

    expect(response).to have_http_status(:ok)
  end

  it "cria um plano" do
    expect {
      post plans_path, params: { plan: { name_plan: "Anual", price: 900, duration_days: 365, active: true } }
    }.to change(Plan, :count).by(1)

    expect(response).to redirect_to(edit_plan_path(Plan.last))
  end

  it "não cria plano sem nome" do
    expect {
      post plans_path, params: { plan: { name_plan: "", price: 100, duration_days: 30 } }
    }.not_to change(Plan, :count)

    expect(response).to have_http_status(:unprocessable_entity)
  end

  it "não cria plano com nome repetido" do
    expect {
      post plans_path, params: { plan: { name_plan: "Mensal", price: 100, duration_days: 30 } }
    }.not_to change(Plan, :count)

    expect(response).to have_http_status(:unprocessable_entity)
  end

  it "abre a edição de um plano" do
    get edit_plan_path(plan)

    expect(response).to have_http_status(:ok)
  end

  it "atualiza um plano" do
    patch plan_path(plan), params: { plan: { price: 120 } }

    expect(response).to redirect_to(plans_path)
    expect(plan.reload.price).to eq(120)
  end

  it "não atualiza com preço negativo" do
    patch plan_path(plan), params: { plan: { price: -10 } }

    expect(response).to have_http_status(:unprocessable_entity)
    expect(plan.reload.price).to eq(100)
  end

  it "remove um plano" do
    expect { delete plan_path(plan) }.to change(Plan, :count).by(-1)

    expect(response).to redirect_to(plans_path)
  end

  it "não remove um plano que tem alunos" do
    create(:student, plan: plan)

    expect { delete plan_path(plan) }.not_to change(Plan, :count)

    expect(response).to have_http_status(:unprocessable_entity)
    expect(response.body).to include("Desative-o em vez de excluir")
  end

  it "mostra 180 dias como Semestral" do
    expect(build(:plan, duration_days: 180).formatted_duration).to eq("Semestral")
  end

  it "não tem mais a página de detalhes (show)" do
    expect { Rails.application.routes.recognize_path("/plans/#{plan.id}", method: :get) }
      .to raise_error(ActionController::RoutingError)
  end
end
