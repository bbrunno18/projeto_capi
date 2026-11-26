<div align="center">

# 🦫 Mundo do Capi

### O bichinho virtual que faz a criança aprender brincando

![Android](https://img.shields.io/badge/Android-3DDC84?style=for-the-badge&logo=android&logoColor=white)
![iOS](https://img.shields.io/badge/iOS-000000?style=for-the-badge&logo=apple&logoColor=white)
![Capacitor](https://img.shields.io/badge/Capacitor-119EFF?style=for-the-badge&logo=capacitor&logoColor=white)
![Supabase](https://img.shields.io/badge/Supabase-3ECF8E?style=for-the-badge&logo=supabase&logoColor=white)

</div>

## 🌟 O que é

**Mundo do Capi** é um app de bichinho virtual educativo. A criança cuida da Capi, faz amizades e aprende com a voz do próprio aparelho. É a ideia do Tamagotchi, refeita para o mundo de hoje: bonita, segura e feita em português.

Um único código gera o app para **Android e iPhone**.

## ✨ Por que ele chama a atenção

- 🐾 **Uma personagem com carinho de verdade.** A Capi tem 4 poses (frente, direita, esquerda e costas) e visual próprio.
- 🔊 **Fala com voz nativa.** O app usa o recurso de voz do próprio celular, sem depender de internet para falar.
- 👫 **Amigos online com segurança.** Dá para pedir amizade, aceitar, enviar presentes e desfazer amizades. O banco só aceita funções controladas (`capi_*`), e ninguém lê as tabelas diretamente.
- 🎨 **Identidade pronta para a loja.** Ícone, tela de abertura e fontes (Baloo 2 e Nunito) já estão incluídos.
- 🤖 **APK automático.** A cada envio ao GitHub, uma automação monta o APK sozinha.

## 🧱 Tecnologia

| Camada | O que usamos |
|---|---|
| App | HTML, CSS e JavaScript puros em um único arquivo (`index.html`) |
| Mobile | Capacitor (Android e iOS) |
| Voz | `@capacitor-community/text-to-speech` |
| Amigos online | Supabase (funções SQL no arquivo `supabase_funcoes.sql`) |
| Entrega | GitHub Actions gera o APK (`.github/workflows/android-apk.yml`) |

## 🚀 Como rodar

Requisito: Node.js 22.

```bash
npm install
```

O jogo vive na pasta `www/`. Neste repositório os arquivos ficam soltos na raiz, e a automação do GitHub organiza as pastas na hora de montar o app. Para montar na sua máquina:

```bash
mkdir -p www/fonts assets/sprites
mv index.html manifest.json www/
mv *.woff2 www/fonts/
mv capi_*.png assets/sprites/
mv icon-*.png splash*.png assets/

npx cap add android        # e/ou: npx cap add ios
npx capacitor-assets generate
npx cap sync
npx cap open android       # abre o Android Studio
```

**Sem instalar nada:** envie o projeto ao GitHub e baixe o APK em *Actions → última execução → Artifacts*.

## 📦 Publicação

- **Google Play:** gere o `.aab` no Android Studio (*Build → Generate Signed App Bundle*) e envie no Play Console. Marque o público infantil e siga o programa "Famílias".
- **iPhone:** precisa de um Mac com Xcode (ou um serviço de build na nuvem) e da conta Apple Developer.
- **ID do pacote:** `br.com.brintelligence.mundodocapi`. Troque em `capacitor.config.json` antes da primeira publicação, se quiser outro.

## 📚 Mais detalhes

O passo a passo completo, em português, está em [`LEIA-ME.md`](LEIA-ME.md).

---

## 🤝 Quer um sistema assim para o seu negócio?

Este projeto faz parte do portfólio da **BR Intelligence**: sistemas sob medida, agentes de IA que atendem no WhatsApp e sites feitos para vender. O foco são empresas e clínicas que querem atender melhor, perder menos clientes e ganhar tempo.

- 💬 **Fale agora com o nosso agente de IA no WhatsApp:** [wa.me/556193541717](https://wa.me/556193541717?text=Ol%C3%A1!%20Vim%20pelo%20seu%20GitHub%20e%20quero%20saber%20mais%20sobre%20os%20seus%20sistemas.)
- ✉️ **E-mail:** [bbrunno18@yahoo.com.br](mailto:bbrunno18@yahoo.com.br)
- 🌐 **Site:** https://br-intelligence.vercel.app
- 💼 **Mais projetos:** https://github.com/bbrunno18
- 📍 **Brasília/DF**, com atendimento para todo o Brasil

> Tem uma ideia, um processo manual que cansa ou um atendimento que perde cliente? Chame o agente no WhatsApp e vamos transformar isso em sistema.

<sub>Criado por **Brunno Almeida** · BR Intelligence</sub>
