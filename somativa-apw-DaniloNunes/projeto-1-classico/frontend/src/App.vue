<script setup>
import { computed } from 'vue'
import { useRoute } from 'vue-router'
import Navbar from './components/Navbar.vue'

const route = useRoute()
const mostrarNavbar = computed(() => Boolean(route.meta.requerLogin))
</script>

<template>
  <Navbar v-if="mostrarNavbar" />
  <RouterView />
</template>
