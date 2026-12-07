# System Gym

Sistema web para a recepção de academias: cadastra alunos, registra mensalidades e mostra quem está em dia, quem está com o plano vencido e como está o faturamento.

[![CI](https://github.com/Robson-M/System-Gym/actions/workflows/ci.yml/badge.svg)](https://github.com/Robson-M/System-Gym/actions/workflows/ci.yml)

🔗 **[Acessar o app](https://system-gym-vg6k.onrender.com)** · **[LinkedIn](https://www.linkedin.com/in/robson-mesquita-45ab00358/)**

> [!NOTE]
> O app está no plano gratuito do Render: após 15 minutos sem acessos ele "hiberna" e o primeiro acesso pode levar cerca de 1 minuto. Depois disso, carrega normalmente.

## Demonstração

![Demonstração do System Gym](docs/demo.gif)

## Sobre o projeto

Desenvolvi este sistema para colocar em prática o que estudei e para ter um projeto completo no portfólio. Ele resolve a rotina de uma recepção de academia: saber quem está com o plano em dia, registrar pagamentos e acompanhar os números do mês. Todos os dados da demonstração são fictícios.

**Login de demonstração:** CPF `22022697898` · senha `123456`
O acesso é compartilhado: outros visitantes podem alterar os dados.

## Funcionalidades

- **Alunos:** cadastro já com o primeiro pagamento, busca por nome enquanto você digita e filtros rápidos (ativos, inativos e vencendo em até 7 dias).
- **Pagamentos:** o valor e o vencimento vêm do plano escolhido, e um novo pagamento só é aceito depois que o anterior vence.
- **Planos:** criar, editar e desativar. Um plano com alunos ou pagamentos não pode ser excluído.
- **Estatísticas:** faturamento, ticket médio, renovações, evasão e gráficos dos últimos 6 meses.
- **Funcionários:** login por CPF; só quem já está logado cadastra novos usuários.
- **Extras:** tema escuro, avisos de aniversariantes do dia e um [guia de uso em PDF](public/guia-do-sistema.pdf). A tela de Catraca é apenas demonstrativa, com dados fictícios.

## Tecnologias

- **Back-end:** Ruby, Ruby on Rails, Devise (login), Sidekiq e sidekiq-cron (tarefas agendadas)
- **Front-end:** HTML gerado pelo servidor, Hotwire (Turbo e Stimulus) e CSS próprio
- **Banco de dados:** PostgreSQL (Neon em produção)
- **Testes e qualidade:** RSpec, FactoryBot, RuboCop, Brakeman e bundler-audit
- **Infra e deploy:** Docker Compose, GitHub Actions (CI, integração contínua) e Render

## Decisões técnicas

- **Rails no padrão MVC** (Model, View, Controller): escolhi porque foi o que estudei e porque ele entrega login, banco e telas num só projeto.
- **Regra do pagamento dentro do modelo:** o valor e o vencimento são calculados automaticamente, para a regra ficar num só lugar e ninguém digitar valores errados.
- **Filtros da lista de alunos no navegador (Stimulus):** os filtros funcionam sem recarregar a página, então a resposta é instantânea.
- **Tarefa diária com Sidekiq:** uma tarefa agendada para as 6h atualiza o status dos alunos. Ela precisa do Redis, que o Docker Compose já sobe no ambiente local.
- **Estatísticas numa classe própria (`GymStatistics`):** separei as contas dos controllers e das telas para deixar o código mais simples de ler.

## Como rodar localmente

**Pré-requisitos:** Git e Docker (com Docker Compose).

1. Clone o repositório:
   ```bash
   git clone https://github.com/Robson-M/System-Gym.git
   cd System-Gym
   ```
2. Crie o arquivo de variáveis de ambiente e preencha usuário, senha e nome do banco (`RAILS_MASTER_KEY` pode ficar vazia para rodar localmente):
   ```bash
   cp .env.example .env
   ```
3. Suba o banco, o Redis e a aplicação. Na primeira vez, o banco é criado e recebe os dados de exemplo:
   ```bash
   docker compose up --build
   ```
4. Acesse http://localhost:3000 e entre com o login de demonstração.

**Testes** (em outro terminal, com a aplicação rodando):
```bash
docker compose exec app bundle exec rspec
```

## Aprendizados e próximos passos

**O que aprendi**
- **Resolução de erros:** corrigir bugs analisando logs e mensagens de erro e investigando o contexto geral do código até encontrar a causa.
- **Tratamento de erros:** validações com mensagens claras na tela, transação no cadastro do aluno (salva tudo ou nada) e bloqueio de exclusões que apagariam o histórico.
- **Ambiente e deploy:** Docker e Docker Compose, Git e GitHub, variáveis de ambiente, Linux e publicação na nuvem (app no Render e banco PostgreSQL no Neon).
- **Banco de dados com Active Record** (o ORM do Rails, que transforma código Ruby em SQL): migrations, associações, validações e como evitar consultas repetidas (problema N+1) com `includes`.
- **Testes automatizados com RSpec:** testes de modelo e de requisição, que passam por rotas, controllers e telas, rodando a cada push no GitHub Actions. Com eles, entendi o ciclo de uma requisição HTTP.

**Próximos passos**
- Integrar com softwares de catraca, para liberar a entrada só de alunos em dia.
- Criar uma tela de configuração inicial para quem começa a usar o sistema do zero.

## Autor

**Robson Mesquita**

- LinkedIn: [linkedin.com/in/robson-mesquita-45ab00358](https://www.linkedin.com/in/robson-mesquita-45ab00358/)
- GitHub: [github.com/Robson-M](https://github.com/Robson-M)
- E-mail: [Robsonmes11@gmail.com](mailto:Robsonmes11@gmail.com)
