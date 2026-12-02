<script setup>
import { reactive, ref } from 'vue'
import { useRouter } from 'vue-router'
import { cadastrar } from '../stores/auth'
import { errosPorCampo, mensagemDeErro } from '../services/erros'

const router = useRouter()

const form = reactive({ nome: '', email: '', senha: '', confirmar_senha: '' })
const erros = reactive({ nome: '', email: '', senha: '', confirmar_senha: '' })
const erroGeral = ref('')
const sucesso = ref('')
const carregando = ref(false)

function validar() {
  erros.nome = form.nome.trim().length >= 2 ? '' : 'Informe seu nome.'
  erros.email = /^\S+@\S+\.\S+$/.test(form.email.trim()) ? '' : 'Informe um e-mail válido.'
  erros.senha = form.senha.length >= 8 ? '' : 'A senha deve ter pelo menos 8 caracteres.'
  erros.confirmar_senha = form.confirmar_senha === form.senha ? '' : 'As senhas não conferem.'
  return !erros.nome && !erros.email && !erros.senha && !erros.confirmar_senha
}

async function criarConta() {
  erroGeral.value = ''
  sucesso.value = ''
  if (!validar()) return

  carregando.value = true
  try {
    await cadastrar({ ...form })
    sucesso.value = 'Conta criada com sucesso! Redirecionando para o login…'
    setTimeout(() => router.push({ name: 'login', query: { cadastro: 'ok' } }), 1200)
  } catch (erro) {
    // Mostra o erro do servidor embaixo do campo certo (ex.: e-mail já usado).
    Object.assign(erros, errosPorCampo(erro))
    erroGeral.value = mensagemDeErro(erro, 'Não foi possível criar a conta.')
  } finally {
    carregando.value = false
  }
}
</script>

<template>
  <main class="auth-pagina">
    <section class="auth-cartao">
      <div class="auth-logo">MangeFlix</div>
      <p class="auth-sub">Crie sua conta gratuita.</p>

      <p v-if="sucesso" class="alerta alerta-sucesso" role="status">{{ sucesso }}</p>
      <p v-if="erroGeral" class="alerta alerta-erro" role="alert">{{ erroGeral }}</p>

      <form novalidate @submit.prevent="criarConta">
        <div class="campo" :class="{ 'com-erro': erros.nome }">
          <label for="nome">Nome</label>
          <input id="nome" v-model="form.nome" type="text" autocomplete="name" />
          <p v-if="erros.nome" class="msg-erro">{{ erros.nome }}</p>
        </div>

        <div class="campo" :class="{ 'com-erro': erros.email }">
          <label for="email">E-mail</label>
          <input id="email" v-model="form.email" type="email" autocomplete="email" />
          <p v-if="erros.email" class="msg-erro">{{ erros.email }}</p>
        </div>

        <div class="campo" :class="{ 'com-erro': erros.senha }">
          <label for="senha">Senha</label>
          <input id="senha" v-model="form.senha" type="password" autocomplete="new-password" />
          <p v-if="erros.senha" class="msg-erro">{{ erros.senha }}</p>
        </div>

        <div class="campo" :class="{ 'com-erro': erros.confirmar_senha }">
          <label for="confirmar">Confirmar senha</label>
          <input id="confirmar" v-model="form.confirmar_senha" type="password" autocomplete="new-password" />
          <p v-if="erros.confirmar_senha" class="msg-erro">{{ erros.confirmar_senha }}</p>
        </div>

        <button class="btn btn-primario btn-bloco" type="submit" :disabled="carregando || Boolean(sucesso)">
          {{ carregando ? 'Criando conta…' : 'Cadastrar' }}
        </button>
      </form>

      <p class="auth-rodape">Já tem conta? <RouterLink to="/login">Entrar</RouterLink></p>
    </section>
  </main>
</template>
