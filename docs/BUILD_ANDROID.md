# Gerar APK Android pelo GitHub Actions

O repositório já contém um projeto Godot 4.3+ e agora possui um preset Android arm64 e um workflow de exportação de APK de depuração.

## Executar pelo celular

1. Abra o repositório no GitHub: https://github.com/itachicommand/Medieval-Survival-RPG
2. Entre na aba **Actions**.
3. Selecione **Build Android APK**.
4. Toque em **Run workflow** e confirme em **Run workflow**.
5. Aguarde o trabalho terminar. Uma execução verde significa que o APK foi exportado.
6. Abra a execução concluída e procure **Artifacts**.
7. Baixe `Medieval-Survival-Android-debug`, extraia o ZIP e instale o APK no Android.

## Observações

- O APK gerado é de depuração e serve para testes no aparelho; não é uma versão pronta para publicação na Play Store.
- A compilação usa Godot 4.3, Java 17 e Android SDK.
- O APK é direcionado a Android ARM64.
- O primeiro build também funciona como validação inicial de importação/exportação. Erros de script ou de recursos precisam ser corrigidos antes de considerar o jogo estável.
- Não coloque senhas, chaves privadas ou arquivos de assinatura de publicação no repositório.
