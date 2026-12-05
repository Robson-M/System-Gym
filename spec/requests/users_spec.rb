require "rails_helper"

RSpec.describe "Usuários", type: :request do
  let(:user) { create(:user) }

  before { sign_in user }

  it "lista os usuários" do
    get users_path

    expect(response).to have_http_status(:ok)
  end

  it "abre o formulário de novo usuário estando logado" do
    get new_user_registration_path

    expect(response).to have_http_status(:ok)
  end

  it "cria um novo usuário sem trocar quem está logado" do
    params = {
      user: {
        name_user: "Mariana Silva",
        cpf: "98765432100",
        phone_user: "11977776666",
        password: "senha123",
        password_confirmation: "senha123"
      }
    }

    expect { post user_registration_path, params: params }.to change(User, :count).by(1)
    expect(response).to redirect_to(users_path)

    get users_path
    expect(controller.current_user).to eq(user)
  end

  it "não cria usuário com CPF repetido" do
    params = { user: { name_user: "Outro", cpf: user.cpf, phone_user: "11977776666", password: "senha123", password_confirmation: "senha123" } }

    expect { post user_registration_path, params: params }.not_to change(User, :count)
  end

  it "exclui outro usuário" do
    other = create(:user)

    expect { delete user_path(other) }.to change(User, :count).by(-1)
    expect(response).to redirect_to(users_path)
  end

  it "não deixa excluir a si mesmo" do
    expect { delete user_path(user) }.not_to change(User, :count)
    expect(response).to redirect_to(users_path)
  end
end
