# Mundo do Capi: app para Android e iPhone

O jogo está em `www/index.html`. As pastas `android/` e `ios/` são os projetos nativos
gerados pelo Capacitor e já vêm com ícone, tela de abertura e voz nativa.

## Antes de tudo

1. Instale o Node.js 22 (https://nodejs.org).
2. Nesta pasta, rode: `npm install`

Sempre que mudar o `www/index.html`, rode `npx cap sync` para levar a mudança aos apps.

## Testar no Android (Windows, Mac ou Linux)

1. Instale o Android Studio (https://developer.android.com/studio).
2. Rode `npx cap open android`. O Android Studio abre o projeto.
3. Ligue o celular no cabo com a "Depuração USB" ativada e clique em ▶ (Run).

Para gerar o APK sem instalar nada: envie esta pasta para um repositório no GitHub.
O arquivo `.github/workflows/android-apk.yml` gera o APK sozinho
(veja em Actions > última execução > Artifacts).

## Publicar na Google Play

1. Crie a conta de desenvolvedor no Google Play Console.
2. No Android Studio: Build > Generate Signed App Bundle (.aab), crie a chave e guarde-a bem.
3. Envie o .aab no Play Console. Na classificação de público, marque crianças e siga o programa "Famílias".

## iPhone

É preciso um Mac com Xcode **ou** um serviço de compilação na nuvem (Capawesome Cloud, Codemagic,
Ionic Appflow), mais a conta Apple Developer.
No Mac: `npx cap open ios`, escolha sua equipe em Signing & Capabilities e clique em ▶.

## Amigos online

O jogo conversa com o projeto Supabase "Mundo do Capi" usando a chave pública (publishable)
que está no `index.html`. Essa chave pode ficar no app: o banco só aceita as funções `capi_*`,
e ninguém lê as tabelas diretamente.

## Identificação do app

- Nome: Mundo do Capi
- ID do pacote: `br.com.brintelligence.mundodocapi` (troque em `capacitor.config.json`
  **antes** da primeira publicação, se quiser outro)

## Visual da Capi

A Capi usa 4 imagens (frente, direita, esquerda, costas) em `assets/sprites/`. Elas já estão embutidas
no `www/index.html` (formato WebP, carregadas uma vez na memória). Para trocar o desenho, gere novas
imagens com fundo transparente e embuta de novo em `window.CAPI_SPR`.

## Sobre esta pasta no GitHub

Aqui ficam só os arquivos-fonte (jogo, ícones, configuração). As pastas `android/` e `ios/` não são
guardadas: o Capacitor cria elas na hora. No computador, rode `npm install`, `npx cap add android`
(e/ou `npx cap add ios`), `npx capacitor-assets generate` e `npx cap sync`.
