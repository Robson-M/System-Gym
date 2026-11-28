import { Controller } from "@hotwired/stimulus"

// Liga e desliga o tema escuro.
// A escolha fica salva no navegador (localStorage), e o script no <head>
// do layout aplica o tema antes de a página aparecer (evita piscar branco).
export default class extends Controller {
  static targets = ["switch"]

  // Ao abrir a página, o botão mostra o tema que está ativo
  connect() {
    this.switchTarget.checked = document.documentElement.dataset.theme === "dark"
  }

  // Chamado quando o botão é clicado
  toggle() {
    const dark = this.switchTarget.checked

    if (dark) {
      document.documentElement.dataset.theme = "dark"
    } else {
      delete document.documentElement.dataset.theme
    }

    localStorage.setItem("theme", dark ? "dark" : "light")
  }
}
