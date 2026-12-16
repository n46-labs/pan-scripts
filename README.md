# Pan scripts

One command sets up a computer for Pan Studio: [Pan CLI](https://www.npmjs.com/package/@pan-stack/cli), [Pan Test](https://www.npmjs.com/package/@pan-stack/test) and everything they need. Run it again to update.

English · [Tiếng Việt](#01) · [简体中文](#02) · [日本語](#03) · [한국어](#04) · [Español](#05) · [Português (Brasil)](#06) · [Français](#07) · [Deutsch](#08) · [Italiano](#09) · [Русский](#10) · [Türkçe](#11) · [Bahasa Indonesia](#12) · [ไทย](#13) · [हिन्दी](#14) · [العربية](#15)

## Install

**Windows** (PowerShell)

```powershell
irm https://raw.githubusercontent.com/n46-labs/pan-scripts/main/install.ps1 | iex
```

**macOS and Linux**

```bash
curl -fsSL https://raw.githubusercontent.com/n46-labs/pan-scripts/main/install.sh | bash
```

When it finishes, open a new terminal and run `pan --version`.

## What it does

The script installs what is missing and skips what you already have.

| Item | Where it comes from |
|---|---|
| Node.js 24 | nodejs.org, checked against its published checksum, in `~/.pan/node` |
| Git | git-scm.com on Windows, Homebrew or Apple developer tools on macOS, your package manager on Linux |
| Python 3.9 or later | python.org on Windows, the same sources as Git elsewhere |
| Pan CLI and Pan Test | npm, always the latest version |
| Chromium | Playwright, the version Pan Test uses |
| `playwright` and `pyyaml` for Python | PyPI, for your account only |
| PAN skills | added to the AI tools found on the computer |

- It needs no administrator rights on Windows and macOS. On Linux it asks for your password only to add a missing system package.
- If no AI tool is installed, it offers Claude Code, Codex or Grok and runs the vendor's own installer.
- If your Node.js is older than 24, it stays installed. New terminals use Node.js 24 first.

## Update

Run the install command again. If everything is current, it takes a few seconds.

## Options

| macOS, Linux | Windows | Effect |
|---|---|---|
| `--check` | `-Check` | Show what is installed and what is missing. Changes nothing. |
| `--ai claude,codex,grok` | `-Ai claude,codex,grok` | Also install these AI tools. `none` skips the question. |
| `--no-python` | `-NoPython` | Skip Python and its packages. |
| `--no-browser` | `-NoBrowser` | Skip Chromium. |
| `--no-skills` | `-NoSkills` | Skip the PAN skills. |

```bash
curl -fsSL https://raw.githubusercontent.com/n46-labs/pan-scripts/main/install.sh | bash -s -- --check
```

```powershell
& ([scriptblock]::Create((irm https://raw.githubusercontent.com/n46-labs/pan-scripts/main/install.ps1))) -Check
```

## If something goes wrong

- **`pan` is not found:** open a new terminal. The current one still has the old PATH.
- **macOS shows a window about developer tools:** confirm it, wait until it finishes, then run the command again. Git and Python come with them.
- **Windows says a file is in use:** close Pan Studio and other terminals, then run the command again.
- **Your company uses a proxy:** set `HTTPS_PROXY` before you run the command.

## Uninstall

```bash
npm uninstall -g @pan-stack/cli @pan-stack/test
```

Then delete `~/.pan/node` and the two lines marked `# Pan` in your shell start-up file. On Windows, delete `%USERPROFILE%\.pan\node` and remove it from your user PATH.

---

<a id="01"></a>

## Tiếng Việt

Một lệnh chuẩn bị máy cho Pan Studio: Pan CLI, Pan Test và mọi thứ chúng cần.

**Cài đặt**

```powershell
# Windows (PowerShell)
irm https://raw.githubusercontent.com/n46-labs/pan-scripts/main/install.ps1 | iex
```

```bash
# macOS, Linux
curl -fsSL https://raw.githubusercontent.com/n46-labs/pan-scripts/main/install.sh | bash
```

- Script cài những phần còn thiếu: Node.js 24, Git, Python, Pan CLI, Pan Test, Chromium cho Playwright, gói Python và skill PAN cho công cụ AI. Phần đã có thì bỏ qua.
- Chạy lại đúng lệnh đó để cập nhật Pan CLI và Pan Test.
- Không cần quyền quản trị. Trên Linux, script chỉ hỏi mật khẩu khi thiếu gói hệ thống.
- Cài xong, mở cửa sổ terminal mới rồi gõ `pan --version`.

Chỉ kiểm tra, không thay đổi gì:

```bash
curl -fsSL https://raw.githubusercontent.com/n46-labs/pan-scripts/main/install.sh | bash -s -- --check
```

```powershell
& ([scriptblock]::Create((irm https://raw.githubusercontent.com/n46-labs/pan-scripts/main/install.ps1))) -Check
```

<a id="02"></a>

## 简体中文

一条命令为 Pan Studio 准备好电脑：Pan CLI、Pan Test 以及它们需要的一切。

**安装**

```powershell
# Windows (PowerShell)
irm https://raw.githubusercontent.com/n46-labs/pan-scripts/main/install.ps1 | iex
```

```bash
# macOS, Linux
curl -fsSL https://raw.githubusercontent.com/n46-labs/pan-scripts/main/install.sh | bash
```

- 脚本只安装缺少的部分：Node.js 24、Git、Python、Pan CLI、Pan Test、Playwright 用的 Chromium、Python 包，以及给 AI 工具用的 PAN 技能。已有的会跳过。
- 再次运行同一条命令即可更新 Pan CLI 和 Pan Test。
- 不需要管理员权限。在 Linux 上，只有缺少系统软件包时才会询问密码。
- 安装完成后，打开新的终端窗口并运行 `pan --version`。

只检查，不做任何更改：

```bash
curl -fsSL https://raw.githubusercontent.com/n46-labs/pan-scripts/main/install.sh | bash -s -- --check
```

```powershell
& ([scriptblock]::Create((irm https://raw.githubusercontent.com/n46-labs/pan-scripts/main/install.ps1))) -Check
```

<a id="03"></a>

## 日本語

コマンド一つで Pan Studio の環境が整います。Pan CLI、Pan Test と、必要なものをすべて入れます。

**インストール**

```powershell
# Windows (PowerShell)
irm https://raw.githubusercontent.com/n46-labs/pan-scripts/main/install.ps1 | iex
```

```bash
# macOS, Linux
curl -fsSL https://raw.githubusercontent.com/n46-labs/pan-scripts/main/install.sh | bash
```

- 足りないものだけを入れます: Node.js 24、Git、Python、Pan CLI、Pan Test、Playwright 用の Chromium、Python パッケージ、AI ツール用の PAN スキル。すでにあるものは飛ばします。
- 同じコマンドをもう一度実行すると、Pan CLI と Pan Test が更新されます。
- 管理者権限は不要です。Linux では、システムパッケージが足りないときだけパスワードを尋ねます。
- 終わったら新しいターミナルを開き、`pan --version` を実行します。

確認だけして何も変更しない場合:

```bash
curl -fsSL https://raw.githubusercontent.com/n46-labs/pan-scripts/main/install.sh | bash -s -- --check
```

```powershell
& ([scriptblock]::Create((irm https://raw.githubusercontent.com/n46-labs/pan-scripts/main/install.ps1))) -Check
```

<a id="04"></a>

## 한국어

명령 하나로 Pan Studio에 필요한 환경을 준비합니다. Pan CLI, Pan Test와 필요한 모든 것을 설치합니다.

**설치**

```powershell
# Windows (PowerShell)
irm https://raw.githubusercontent.com/n46-labs/pan-scripts/main/install.ps1 | iex
```

```bash
# macOS, Linux
curl -fsSL https://raw.githubusercontent.com/n46-labs/pan-scripts/main/install.sh | bash
```

- 없는 것만 설치합니다: Node.js 24, Git, Python, Pan CLI, Pan Test, Playwright용 Chromium, Python 패키지, AI 도구용 PAN 스킬. 이미 있는 것은 건너뜁니다.
- 같은 명령을 다시 실행하면 Pan CLI와 Pan Test가 업데이트됩니다.
- 관리자 권한이 필요 없습니다. Linux에서는 시스템 패키지가 없을 때만 암호를 묻습니다.
- 설치가 끝나면 새 터미널을 열고 `pan --version`을 실행하세요.

변경 없이 확인만 하려면:

```bash
curl -fsSL https://raw.githubusercontent.com/n46-labs/pan-scripts/main/install.sh | bash -s -- --check
```

```powershell
& ([scriptblock]::Create((irm https://raw.githubusercontent.com/n46-labs/pan-scripts/main/install.ps1))) -Check
```

<a id="05"></a>

## Español

Un solo comando prepara el equipo para Pan Studio: Pan CLI, Pan Test y todo lo que necesitan.

**Instalación**

```powershell
# Windows (PowerShell)
irm https://raw.githubusercontent.com/n46-labs/pan-scripts/main/install.ps1 | iex
```

```bash
# macOS, Linux
curl -fsSL https://raw.githubusercontent.com/n46-labs/pan-scripts/main/install.sh | bash
```

- El script instala solo lo que falta: Node.js 24, Git, Python, Pan CLI, Pan Test, Chromium para Playwright, los paquetes de Python y las skills de PAN para herramientas de IA. Lo que ya está se omite.
- Ejecuta el mismo comando otra vez para actualizar Pan CLI y Pan Test.
- No hacen falta permisos de administrador. En Linux, el script pide la contraseña solo si falta un paquete del sistema.
- Al terminar, abre una terminal nueva y ejecuta `pan --version`.

Solo comprobar, sin cambiar nada:

```bash
curl -fsSL https://raw.githubusercontent.com/n46-labs/pan-scripts/main/install.sh | bash -s -- --check
```

```powershell
& ([scriptblock]::Create((irm https://raw.githubusercontent.com/n46-labs/pan-scripts/main/install.ps1))) -Check
```

<a id="06"></a>

## Português (Brasil)

Um único comando prepara o computador para o Pan Studio: Pan CLI, Pan Test e tudo de que eles precisam.

**Instalação**

```powershell
# Windows (PowerShell)
irm https://raw.githubusercontent.com/n46-labs/pan-scripts/main/install.ps1 | iex
```

```bash
# macOS, Linux
curl -fsSL https://raw.githubusercontent.com/n46-labs/pan-scripts/main/install.sh | bash
```

- O script instala só o que falta: Node.js 24, Git, Python, Pan CLI, Pan Test, Chromium para o Playwright, pacotes Python e as skills PAN para ferramentas de IA. O que já existe é ignorado.
- Execute o mesmo comando de novo para atualizar o Pan CLI e o Pan Test.
- Não precisa de permissão de administrador. No Linux, o script pede a senha só quando falta um pacote do sistema.
- Ao terminar, abra um novo terminal e execute `pan --version`.

Só verificar, sem mudar nada:

```bash
curl -fsSL https://raw.githubusercontent.com/n46-labs/pan-scripts/main/install.sh | bash -s -- --check
```

```powershell
& ([scriptblock]::Create((irm https://raw.githubusercontent.com/n46-labs/pan-scripts/main/install.ps1))) -Check
```

<a id="07"></a>

## Français

Une seule commande prépare l’ordinateur pour Pan Studio : Pan CLI, Pan Test et tout ce dont ils ont besoin.

**Installation**

```powershell
# Windows (PowerShell)
irm https://raw.githubusercontent.com/n46-labs/pan-scripts/main/install.ps1 | iex
```

```bash
# macOS, Linux
curl -fsSL https://raw.githubusercontent.com/n46-labs/pan-scripts/main/install.sh | bash
```

- Le script installe seulement ce qui manque : Node.js 24, Git, Python, Pan CLI, Pan Test, Chromium pour Playwright, les paquets Python et les skills PAN pour les outils d’IA. Ce qui est déjà présent est ignoré.
- Relancez la même commande pour mettre à jour Pan CLI et Pan Test.
- Aucun droit d’administrateur n’est nécessaire. Sous Linux, le script demande le mot de passe seulement s’il manque un paquet système.
- Ensuite, ouvrez un nouveau terminal et lancez `pan --version`.

Vérifier sans rien modifier :

```bash
curl -fsSL https://raw.githubusercontent.com/n46-labs/pan-scripts/main/install.sh | bash -s -- --check
```

```powershell
& ([scriptblock]::Create((irm https://raw.githubusercontent.com/n46-labs/pan-scripts/main/install.ps1))) -Check
```

<a id="08"></a>

## Deutsch

Ein Befehl richtet den Computer für Pan Studio ein: Pan CLI, Pan Test und alles, was sie brauchen.

**Installation**

```powershell
# Windows (PowerShell)
irm https://raw.githubusercontent.com/n46-labs/pan-scripts/main/install.ps1 | iex
```

```bash
# macOS, Linux
curl -fsSL https://raw.githubusercontent.com/n46-labs/pan-scripts/main/install.sh | bash
```

- Das Skript installiert nur, was fehlt: Node.js 24, Git, Python, Pan CLI, Pan Test, Chromium für Playwright, Python-Pakete und die PAN-Skills für KI-Werkzeuge. Vorhandenes wird übersprungen.
- Führe denselben Befehl erneut aus, um Pan CLI und Pan Test zu aktualisieren.
- Administratorrechte sind nicht nötig. Unter Linux fragt das Skript nur nach dem Passwort, wenn ein Systempaket fehlt.
- Öffne danach ein neues Terminal und führe `pan --version` aus.

Nur prüfen, nichts ändern:

```bash
curl -fsSL https://raw.githubusercontent.com/n46-labs/pan-scripts/main/install.sh | bash -s -- --check
```

```powershell
& ([scriptblock]::Create((irm https://raw.githubusercontent.com/n46-labs/pan-scripts/main/install.ps1))) -Check
```

<a id="09"></a>

## Italiano

Un solo comando prepara il computer per Pan Studio: Pan CLI, Pan Test e tutto ciò che serve.

**Installazione**

```powershell
# Windows (PowerShell)
irm https://raw.githubusercontent.com/n46-labs/pan-scripts/main/install.ps1 | iex
```

```bash
# macOS, Linux
curl -fsSL https://raw.githubusercontent.com/n46-labs/pan-scripts/main/install.sh | bash
```

- Lo script installa solo ciò che manca: Node.js 24, Git, Python, Pan CLI, Pan Test, Chromium per Playwright, i pacchetti Python e le skill PAN per gli strumenti di IA. Ciò che è già presente viene saltato.
- Esegui di nuovo lo stesso comando per aggiornare Pan CLI e Pan Test.
- Non servono permessi di amministratore. Su Linux lo script chiede la password solo se manca un pacchetto di sistema.
- Al termine, apri un nuovo terminale ed esegui `pan --version`.

Solo controllo, senza modifiche:

```bash
curl -fsSL https://raw.githubusercontent.com/n46-labs/pan-scripts/main/install.sh | bash -s -- --check
```

```powershell
& ([scriptblock]::Create((irm https://raw.githubusercontent.com/n46-labs/pan-scripts/main/install.ps1))) -Check
```

<a id="10"></a>

## Русский

Одна команда готовит компьютер к работе с Pan Studio: Pan CLI, Pan Test и всё, что им нужно.

**Установка**

```powershell
# Windows (PowerShell)
irm https://raw.githubusercontent.com/n46-labs/pan-scripts/main/install.ps1 | iex
```

```bash
# macOS, Linux
curl -fsSL https://raw.githubusercontent.com/n46-labs/pan-scripts/main/install.sh | bash
```

- Скрипт ставит только то, чего не хватает: Node.js 24, Git, Python, Pan CLI, Pan Test, Chromium для Playwright, пакеты Python и навыки PAN для ИИ-инструментов. Что уже есть, пропускается.
- Чтобы обновить Pan CLI и Pan Test, запустите ту же команду ещё раз.
- Права администратора не нужны. В Linux скрипт спросит пароль, только если не хватает системного пакета.
- После установки откройте новый терминал и выполните `pan --version`.

Только проверить, ничего не меняя:

```bash
curl -fsSL https://raw.githubusercontent.com/n46-labs/pan-scripts/main/install.sh | bash -s -- --check
```

```powershell
& ([scriptblock]::Create((irm https://raw.githubusercontent.com/n46-labs/pan-scripts/main/install.ps1))) -Check
```

<a id="11"></a>

## Türkçe

Tek komut bilgisayarı Pan Studio için hazırlar: Pan CLI, Pan Test ve ihtiyaç duydukları her şey.

**Kurulum**

```powershell
# Windows (PowerShell)
irm https://raw.githubusercontent.com/n46-labs/pan-scripts/main/install.ps1 | iex
```

```bash
# macOS, Linux
curl -fsSL https://raw.githubusercontent.com/n46-labs/pan-scripts/main/install.sh | bash
```

- Betik yalnızca eksikleri kurar: Node.js 24, Git, Python, Pan CLI, Pan Test, Playwright için Chromium, Python paketleri ve yapay zekâ araçları için PAN becerileri. Zaten olanlar atlanır.
- Pan CLI ve Pan Test’i güncellemek için aynı komutu yeniden çalıştırın.
- Yönetici izni gerekmez. Linux’ta betik yalnızca bir sistem paketi eksikse parola sorar.
- Bitince yeni bir terminal açıp `pan --version` yazın.

Hiçbir şeyi değiştirmeden yalnızca denetlemek için:

```bash
curl -fsSL https://raw.githubusercontent.com/n46-labs/pan-scripts/main/install.sh | bash -s -- --check
```

```powershell
& ([scriptblock]::Create((irm https://raw.githubusercontent.com/n46-labs/pan-scripts/main/install.ps1))) -Check
```

<a id="12"></a>

## Bahasa Indonesia

Satu perintah menyiapkan komputer untuk Pan Studio: Pan CLI, Pan Test, dan semua yang dibutuhkan.

**Pemasangan**

```powershell
# Windows (PowerShell)
irm https://raw.githubusercontent.com/n46-labs/pan-scripts/main/install.ps1 | iex
```

```bash
# macOS, Linux
curl -fsSL https://raw.githubusercontent.com/n46-labs/pan-scripts/main/install.sh | bash
```

- Skrip hanya memasang yang belum ada: Node.js 24, Git, Python, Pan CLI, Pan Test, Chromium untuk Playwright, paket Python, dan skill PAN untuk alat AI. Yang sudah ada dilewati.
- Jalankan perintah yang sama lagi untuk memperbarui Pan CLI dan Pan Test.
- Tidak perlu hak administrator. Di Linux, skrip meminta kata sandi hanya jika ada paket sistem yang kurang.
- Setelah selesai, buka terminal baru lalu jalankan `pan --version`.

Hanya memeriksa, tanpa mengubah apa pun:

```bash
curl -fsSL https://raw.githubusercontent.com/n46-labs/pan-scripts/main/install.sh | bash -s -- --check
```

```powershell
& ([scriptblock]::Create((irm https://raw.githubusercontent.com/n46-labs/pan-scripts/main/install.ps1))) -Check
```

<a id="13"></a>

## ไทย

คำสั่งเดียวเตรียมเครื่องให้พร้อมใช้ Pan Studio: Pan CLI, Pan Test และทุกอย่างที่ต้องใช้

**การติดตั้ง**

```powershell
# Windows (PowerShell)
irm https://raw.githubusercontent.com/n46-labs/pan-scripts/main/install.ps1 | iex
```

```bash
# macOS, Linux
curl -fsSL https://raw.githubusercontent.com/n46-labs/pan-scripts/main/install.sh | bash
```

- สคริปต์ติดตั้งเฉพาะสิ่งที่ยังไม่มี: Node.js 24, Git, Python, Pan CLI, Pan Test, Chromium สำหรับ Playwright, แพ็กเกจ Python และสกิล PAN สำหรับเครื่องมือ AI สิ่งที่มีอยู่แล้วจะข้ามไป
- รันคำสั่งเดิมอีกครั้งเพื่ออัปเดต Pan CLI และ Pan Test
- ไม่ต้องใช้สิทธิ์ผู้ดูแลระบบ บน Linux สคริปต์จะถามรหัสผ่านเฉพาะเมื่อขาดแพ็กเกจของระบบ
- เมื่อเสร็จแล้ว เปิดเทอร์มินัลใหม่แล้วรัน `pan --version`

ตรวจสอบอย่างเดียว ไม่เปลี่ยนแปลงอะไร:

```bash
curl -fsSL https://raw.githubusercontent.com/n46-labs/pan-scripts/main/install.sh | bash -s -- --check
```

```powershell
& ([scriptblock]::Create((irm https://raw.githubusercontent.com/n46-labs/pan-scripts/main/install.ps1))) -Check
```

<a id="14"></a>

## हिन्दी

एक ही कमांड कंप्यूटर को Pan Studio के लिए तैयार करती है: Pan CLI, Pan Test और उनकी ज़रूरत की हर चीज़।

**इंस्टॉल करना**

```powershell
# Windows (PowerShell)
irm https://raw.githubusercontent.com/n46-labs/pan-scripts/main/install.ps1 | iex
```

```bash
# macOS, Linux
curl -fsSL https://raw.githubusercontent.com/n46-labs/pan-scripts/main/install.sh | bash
```

- स्क्रिप्ट सिर्फ़ वही इंस्टॉल करती है जो नहीं है: Node.js 24, Git, Python, Pan CLI, Pan Test, Playwright के लिए Chromium, Python पैकेज और AI टूल के लिए PAN स्किल। जो पहले से है उसे छोड़ देती है।
- Pan CLI और Pan Test अपडेट करने के लिए वही कमांड फिर चलाएँ।
- एडमिनिस्ट्रेटर अधिकार की ज़रूरत नहीं है। Linux पर पासवर्ड तभी पूछा जाता है जब कोई सिस्टम पैकेज न हो।
- पूरा होने पर नया टर्मिनल खोलें और `pan --version` चलाएँ।

बिना कुछ बदले सिर्फ़ जाँचने के लिए:

```bash
curl -fsSL https://raw.githubusercontent.com/n46-labs/pan-scripts/main/install.sh | bash -s -- --check
```

```powershell
& ([scriptblock]::Create((irm https://raw.githubusercontent.com/n46-labs/pan-scripts/main/install.ps1))) -Check
```

<a id="15"></a>

## العربية

<p dir="rtl">أمر واحد يجهّز الحاسوب لاستخدام Pan Studio: ‏Pan CLI و Pan Test وكل ما يحتاجانه.</p>

**التثبيت**

```powershell
# Windows (PowerShell)
irm https://raw.githubusercontent.com/n46-labs/pan-scripts/main/install.ps1 | iex
```

```bash
# macOS, Linux
curl -fsSL https://raw.githubusercontent.com/n46-labs/pan-scripts/main/install.sh | bash
```

<ul dir="rtl"><li>يثبّت السكربت ما ينقص فقط: Node.js 24 و Git و Python و Pan CLI و Pan Test و Chromium من أجل Playwright وحزم Python ومهارات PAN لأدوات الذكاء الاصطناعي. ويتخطى ما هو موجود.</li><li>شغّل الأمر نفسه مرة أخرى لتحديث Pan CLI و Pan Test.</li><li>لا حاجة إلى صلاحيات المسؤول. على Linux يطلب السكربت كلمة المرور فقط عند نقص حزمة من النظام.</li><li>بعد الانتهاء، افتح نافذة طرفية جديدة وشغّل <code>pan --version</code>.</li></ul>

للفحص فقط دون أي تغيير:

```bash
curl -fsSL https://raw.githubusercontent.com/n46-labs/pan-scripts/main/install.sh | bash -s -- --check
```

```powershell
& ([scriptblock]::Create((irm https://raw.githubusercontent.com/n46-labs/pan-scripts/main/install.ps1))) -Check
```

## License

NaNa Software. See LICENSE.txt.
