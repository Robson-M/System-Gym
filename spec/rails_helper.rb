require "spec_helper"

# Testes sempre rodam no ambiente de teste, mesmo dentro do Docker
# (o compose.yml define RAILS_ENV=development).
ENV["RAILS_ENV"] = "test"

# No Docker, DATABASE_URL aponta para o banco de desenvolvimento.
# Trocamos só o nome do banco para os testes nunca tocarem nos dados reais.
if ENV["DATABASE_URL"] && !ENV["DATABASE_URL"].empty?
  ENV["DATABASE_URL"] = ENV["DATABASE_URL"].sub(%r{/[^/]*\z}, "/academia_test")
end

require_relative "../config/environment"
abort("Rodando em produção!") if Rails.env.production?
require "rspec/rails"
require "factory_bot_rails"
require "database_cleaner/active_record"
require "shoulda/matchers"

# Trava de segurança: a limpeza abaixo apaga todas as tabelas.
unless ActiveRecord::Base.connection_db_config.database.to_s.include?("test")
  abort("Banco errado! Os testes só rodam em um banco com 'test' no nome.")
end

# Cria o banco de teste na primeira vez e o mantém igual ao schema atual.
begin
  ActiveRecord::Base.connection.verify!
rescue ActiveRecord::NoDatabaseError
  ActiveRecord::Tasks::DatabaseTasks.create(ActiveRecord::Base.connection_db_config)
end
ActiveRecord::Migration.maintain_test_schema!

RSpec::Matchers.define_negated_matcher :not_change, :change

RSpec.configure do |config|
  config.include FactoryBot::Syntax::Methods
  config.include Devise::Test::IntegrationHelpers, type: :request
  config.include ActiveSupport::Testing::TimeHelpers

  # Cada teste roda numa transação do próprio Rails, desfeita no final.
  config.use_transactional_fixtures = true

  config.before(:suite) do
    DatabaseCleaner.allow_remote_database_url = true
    DatabaseCleaner.clean_with(:truncation)
  end

  config.infer_spec_type_from_file_location!
  config.filter_rails_from_backtrace!
end

Shoulda::Matchers.configure do |config|
  config.integrate do |with|
    with.test_framework :rspec
    with.library :rails
  end
end
