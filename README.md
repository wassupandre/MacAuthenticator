# macAuthenticator

Autenticador 2FA minimalista e nativo para a barra de menus do macOS, escrito em **Swift puro em um único arquivo** e sem nenhuma dependência externa.

![Interface do macAuthenticator na barra de menus do macOS](sample.webp)

## Sobre o Projeto

O **macAuthenticator** nasceu como um projeto prático entre colegas de trabalho para incentivar a programação e explorar o que é possível construir no macOS usando apenas os frameworks nativos da Apple (`AppKit`, `CryptoKit`, `CoreImage`, `Security`, `ServiceManagement` e `Carbon`), sem bibliotecas de terceiros, gerenciadores de pacotes ou servidores em segundo plano.

Todo o código-fonte vive em um único arquivo (`macAuthenticator.swift`) fácil de ler, auditar e compilar direto pelo terminal.

---

## Funcionalidades

* **Multi-protocolo 2FA:**
  * **TOTP** e **HOTP** padrão (RFC 4226 / RFC 6238) com suporte a `SHA-1`, `SHA-256` e `SHA-512`.
  * Chaves em **Base32** e **Hexadecimal**.
  * **Steam Guard** (códigos alfanuméricos de 5 caracteres com alfabeto customizado).
  * **Battle.net** (códigos numéricos de 8 dígitos).
* **Importação Flexível de QR Codes:**
  * Lê imagens diretamente do disco usando `CoreImage` (`CIDetector`).
  * Suporta URIs individuais (`otpauth://...`) e **exportação em lote do Google Authenticator** (`otpauth-migration://...`) por meio de um parser Protobuf implementado do zero.
  * Permite selecionar **várias imagens de uma vez**. Quando o Google Authenticator divide a exportação em vários QR codes ("1 de N"), o app avisa se algum ficou faltando.
* **Organização e Gerenciamento de Contas:**
  * **Reordenação por Drag and Drop:** arraste qualquer item da lista para reorganizar a ordem dos códigos de forma fluida e persistente.
  * **Arquivo de Removidos:** clique no ícone `-` à esquerda de qualquer conta para ocultá-la da tela principal sem perder a chave; acesse **Removidos** no menu de clique direito para restaurar ou excluir permanentemente.
* **Atalho Global Personalizável:**
  * Configure qualquer combinação de teclas (ex: `⌥⌘A`) pelo menu **Configurar atalho…** para abrir ou fechar o popover rapidamente de qualquer aplicativo, sem precisar conceder permissões de Acessibilidade.
* **Multi-idiomas Automático:**
  * Detecta automaticamente o idioma configurado no macOS (`Locale.preferredLanguages`), com traduções nativas para **Português**, **Inglês**, **Espanhol**, **Francês**, **Alemão**, **Italiano**, **Japonês** e **Chinês Simplificado**.
* **Experiência Nativa na Barra de Menus:**
  * Ícone vetorial customizado (*Template Image*) que se adapta automaticamente ao **Light Mode** e **Dark Mode** do macOS.
  * **Clique esquerdo:** abre o popover limpo com os códigos ativos e destaque em vermelho nos últimos 5 segundos antes da renovação.
  * **Clique no código:** copia o token para a área de transferência com feedback visual (`Copiado!`).
  * **Clique direito (ou `Ctrl + Clique`):** abre o menu contextual com **Importar QR code…**, **Removidos**, **Configurar atalho…**, **Início automático** (integrado aos *Itens de Início* do macOS com indicador `✓`), **Verificar atualizações…** e **Sair do macAuthenticator** (`⌘Q`).

---

## Arquitetura de Segurança

* **Offline por padrão:** A única conexão de rede acontece quando você clica em **Verificar atualizações…**, que consulta a API pública de releases do GitHub e baixa o `.zip` da nova versão. Nenhuma chave, código ou dado pessoal sai da máquina.
* **Armazenamento no macOS Keychain:** Todas as chaves secretas (ativas e removidas) são criptografadas e gerenciadas pelo sistema operacional via `Security.framework` (`SecItemAdd` / `SecItemUpdate`), configuradas com `kSecAttrAccessibleWhenUnlockedThisDeviceOnly` (acessíveis apenas com o Mac desbloqueado e não sincronizáveis/exportáveis).
* **Proteção da Área de Transferência:** Ao copiar um token, o app anexa os marcadores `org.nspasteboard.TransientType` e `org.nspasteboard.ConcealedType` para impedir que gerenciadores de histórico (como Raycast, Alfred ou Maccy) registrem o código, além de limpar o clipboard automaticamente após **30 segundos**.
* **Bloqueio de Captura de Tela:** A janela do popover utiliza `sharingType = .none`, tornando os códigos invisíveis durante compartilhamentos de tela ou gravações.

* **Atualização Automática:**
  * **Verificar atualizações…** no menu de clique direito consulta a última release em [github.com/wassupandre/MacAuthenticator/releases](https://github.com/wassupandre/MacAuthenticator/releases). Se houver versão mais nova, o app baixa o `MacAuthenticator.zip`, valida o pacote e a assinatura, substitui o `.app` e reinicia sozinho. Caso contrário, informa que você já está na versão mais recente.

---

## Versionamento e Deploy

A versão do app fica em `AppInfo.version` no `MacAuthenticator.swift`; o `build.sh` a copia para o `Info.plist`. Para publicar uma nova versão (requer `brew install gh && gh auth login`):

```bash
./deploy.sh              # 1.0.0 -> 1.0.1
./deploy.sh minor        # 1.0.0 -> 1.1.0
./deploy.sh 2.0.0 "Notas da versão"
```

O script atualiza a versão, roda o `build.sh` (gera o `.app` com ícone e o `.zip`), faz commit, cria a tag `vX.Y.Z`, envia para o GitHub e publica a release com o `MacAuthenticator.zip` anexado.

---

## Pré-requisitos e Compilação

Você precisa apenas de um Mac com as **Command Line Tools** do Xcode instaladas:

```bash
xcode-select --install
```

### Compilar e rodar pelo terminal

```bash
git clone https://github.com/seu-usuario/macAuthenticator.git
cd macAuthenticator
swiftc macAuthenticator.swift -o macAuthenticator
./macAuthenticator
```

### Empacotar como um `.app` nativo do macOS (Recomendado)

Para executá-lo com duplo clique sem manter uma janela de terminal aberta, sem aparecer no Dock e com suporte completo à opção **Início automático**:

```bash
mkdir -p macAuthenticator.app/Contents/MacOS
swiftc macAuthenticator.swift -o macAuthenticator.app/Contents/MacOS/macAuthenticator

cat << 'EOF' > macAuthenticator.app/Contents/Info.plist
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>CFBundleExecutable</key>
    <string>macAuthenticator</string>
    <key>CFBundleIdentifier</key>
    <string>com.macauthenticator.2fa</string>
    <key>CFBundleName</key>
    <string>macAuthenticator</string>
    <key>CFBundlePackageType</key>
    <string>APPL</string>
    <key>LSUIElement</key>
    <true/>
</dict>
</plist>
EOF

open macAuthenticator.app
```

---

## Como Usar

1. Execute o `macAuthenticator` e clique com o **botão direito** no ícone da barra de menus superior do macOS.
2. Selecione **Importar QR code…** e escolha uma imagem (PNG, JPG, captura de tela, etc.) contendo o QR Code 2FA do serviço desejado.
3. Clique com o **botão esquerdo** no ícone (ou use o atalho global configurado) para visualizar seus códigos e clique sobre qualquer número para copiá-lo automaticamente.
4. Arraste os itens para reordená-los ou clique no ícone `-` à esquerda do nome para movê-los para **Removidos**.

### Testando outros idiomas via terminal

Você pode testar qualquer um dos idiomas suportados sem alterar o idioma global do seu Mac:

```bash
./macAuthenticator -AppleLanguages "(en)"   # Inglês
./macAuthenticator -AppleLanguages "(es)"   # Espanhol
./macAuthenticator -AppleLanguages "(ja)"   # Japonês
```

---

## Guia de Leitura do Código

O arquivo `macAuthenticator.swift` está dividido em 7 blocos principais para facilitar o estudo em grupo:

| Seção | O que faz | Conceitos envolvidos |
| :--- | :--- | :--- |
| `MARK: - Localização (Multi-idiomas)` | Detecta o idioma do macOS e traduz toda a interface. | `Locale.preferredLanguages`, dicionários tipados por `enum`. |
| `MARK: - Atalho Global (Carbon HotKey)` | Registra atalhos globais do sistema e captura teclas na UI. | `Carbon` (`RegisterEventHotKey`, `UCKeyTranslate`) e `UserDefaults`. |
| `MARK: - Modelo` | Define `OTPEntry`, `VaultData`, `OTPType` e `OTPAlgorithm`. | `Codable`, `Enums` com raw values. |
| `MARK: - Lógica OTP` | Implementa Base32, Hex, HMAC e Dynamic Truncation. | Manipulação de bits (*bitwise*), Big-Endian e `CryptoKit`. |
| `MARK: - Importação de QR code` | Lê imagens e interpreta URIs e payloads do Google Auth. | `CoreImage` (`CIDetector`), `URLComponents` e decodificação binária de Protobuf (`Varint`). |
| `MARK: - Armazenamento Seguro` | Salva, atualiza e migra contas ativas e removidas no Keychain. | `Security.framework` (`CFDictionary`, `SecItem*`). |
| `MARK: - Interface` | Constrói o ícone vetorial, popover, drag & drop e menu contextual. | `AppKit` (`NSBezierPath`, `NSStatusItem`, `NSPopover`, `SMAppService`). |

---

## Ideias de Evolução (Desafios para o Time)

Quer praticar contribuindo com o projeto? Algumas ideias para implementar:

* [ ] Capturar QR Codes diretamente da tela sem precisar salvar um arquivo de imagem antes (`ScreenCaptureKit`).
* [ ] Adicionar barra de progresso circular mostrando o tempo restante de cada token.
* [ ] Adicionar campo de busca rápida quando houver muitas contas cadastradas.
* [ ] Criar script automatizado para gerar um instalador `.dmg` com ícone `.icns` personalizado.