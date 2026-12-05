require "rails_helper"

RSpec.describe "Outras páginas", type: :request do
  let(:user) { create(:user) }
  let!(:gym) { create(:gym, gym_name: "Academia Teste") }

  before { sign_in user }

  it "abre as configurações" do
    get settings_path

    expect(response).to have_http_status(:ok)
    expect(response.body).to include("Academia Teste")
  end

  it "atualiza os dados da academia" do
    patch gym_path(gym), params: { gym: { gym_name: "Academia Nova" } }

    expect(response).to redirect_to(settings_path)
    expect(gym.reload.gym_name).to eq("Academia Nova")
  end

  it "abre a catraca" do
    get turnstiles_path

    expect(response).to have_http_status(:ok)
  end

  it "abre as estatísticas sem nenhum dado" do
    get statistics_path

    expect(response).to have_http_status(:ok)
  end

  it "abre as estatísticas com alunos e pagamentos" do
    student = create(:student)
    create(:payment, student: student, plan: student.plan)

    get statistics_path

    expect(response).to have_http_status(:ok)
  end
end
