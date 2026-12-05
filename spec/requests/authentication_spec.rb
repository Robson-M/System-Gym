require "rails_helper"

RSpec.describe "Autenticação", type: :request do
  let!(:user) { create(:user) }

  it "redireciona para o login quando não está logado" do
    get students_path

    expect(response).to redirect_to(new_user_session_path)
  end

  it "faz login com CPF e senha" do
    post user_session_path, params: { user: { cpf: user.cpf, password: "12345678" } }

    expect(response).to redirect_to(root_path)
    follow_redirect!
    expect(response).to have_http_status(:ok)
  end

  it "não faz login com senha errada" do
    post user_session_path, params: { user: { cpf: user.cpf, password: "senha-errada" } }

    expect(response).to have_http_status(:unprocessable_entity)
  end

  it "faz logout e volta para o login" do
    sign_in user
    delete destroy_user_session_path

    expect(response).to redirect_to(new_user_session_path)
  end
end
