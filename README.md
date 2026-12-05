# Solus-Os-up-Date-System

**A simple Bash script that runs the routine eopkg and Flatpak maintenance commands on Solus in one go.**

![Shell: Bash](https://img.shields.io/badge/shell-Bash-4EAA25?logo=gnubash&logoColor=white)
![Platform: Solus](https://img.shields.io/badge/platform-Solus-5294E2?logo=solus&logoColor=white)

[English](#english) | [العربية](#arabic)

---

<a id="english"></a>

## English

### Overview

`update.sh` runs a fixed sequence of `eopkg` (the Solus package manager) and Flatpak commands to check, update, and tidy a Solus system. It asks for your `sudo` password once at the start (or runs the commands directly when started as root), answers each command automatically with `-y`, and prints a section header and an OK or error message for each step.

### What it does

1. **Clean:** `eopkg clean -y` clears stale eopkg locks left by an interrupted run, so they cannot block the steps below.
2. **Configure-pending:** `eopkg configure-pending` finishes configuring any packages left half-installed by an interrupted run.
3. **Rebuild-db:** `eopkg rebuild-db -y` rebuilds the eopkg package databases.
4. **Check:** `eopkg check` verifies the installed packages.
5. **Update-repo:** `eopkg update-repo -y` refreshes the repository index.
6. **Upgrade:** `eopkg upgrade -y` upgrades installed packages.
7. **Remove:** `eopkg rmo -y` (remove-orphans) removes orphaned packages that are no longer needed.
8. **Flatpak Update:** `flatpak update -y` updates installed Flatpak apps (skipped if Flatpak is not installed).

> **Error handling:** If an `eopkg` step fails, the script prints which step failed and stops with that step's exit code. The Check and Flatpak steps only print a warning and let the script continue; if any warning occurred, the script ends with exit code 2. It exits with 0 when every step succeeds.
> **Summary:** at the end the script reports how many steps succeeded, how long the run took, and whether a reboot is recommended (detected when the running kernel package was upgraded, or when `/run/reboot-required` exists).

### Requirements

- Solus
- Bash
- A user account with `sudo` privileges (you will be prompted for your password)
- Flatpak (optional; the Flatpak step is skipped without it)

### Installation

```bash
git clone https://github.com/fahad4x4/Solus-Os-up-Date-System.git
cd Solus-Os-up-Date-System
chmod +x update.sh
```

### Usage

Run it as your normal user; the script asks for your `sudo` password once and uses `sudo` for each command itself (running it as root also works):

```bash
./update.sh
```

### Options

| Option | Meaning |
| --- | --- |
| `-h`, `--help` | Show usage and exit |
| `-V`, `--version` | Show the script version and exit |
| `-n`, `--dry-run` | Print every command without running anything; needs no password |
| `-l FILE`, `--log FILE` | Append the same output to `FILE` |
| `-q`, `--quiet` | Print warnings and errors only (command output still shows) |

```bash
./update.sh --dry-run          # see exactly what would run
./update.sh --log ~/solus-update.log
```

Colours are dropped automatically when the output is redirected, or when `NO_COLOR` is set.

### Exit codes

| Code | Meaning |
| --- | --- |
| `0` | Every step succeeded |
| `2` | Finished, but at least one optional step warned |
| any other | The failing step's own exit code; the script stops at that step |

### Project structure

```
Solus-Os-up-Date-System/
├── update.sh    # The maintenance script
└── README.md    # This file
```

### License

Released under the [MIT License](LICENSE). Copyright © 2026 Fahad ALGhathbar (فهد الغثبر).

### Author

**Fahad ALGhathbar**, GitHub: [@fahad4x4](https://github.com/fahad4x4)

---

<a id="arabic"></a>

## العربية

<div dir="rtl">

### نظرة عامة

ينفّذ السكربت `update.sh` تسلسلًا ثابتًا من أوامر `eopkg` (مدير الحزم في نظام Solus) وأوامر Flatpak لفحص النظام وتحديثه وتنظيفه. يطلب كلمة مرور `sudo` مرة واحدة في البداية (أو يشغّل الأوامر مباشرة إذا بدأته بصلاحيات root)، ويُشغّل كل أمر مع الخيار `-y` للموافقة التلقائية، ويطبع عنوانًا ورسالة نجاح أو خطأ لكل خطوة.

### ماذا يفعل

1. **التنظيف:** `eopkg clean -y` يزيل أقفال eopkg العالقة من تشغيل سابق انقطع، حتى لا تعطّل الخطوات التالية.
2. **إكمال الإعداد المعلّق:** `eopkg configure-pending` يُكمل إعداد الحزم التي بقيت دون إعداد بسبب تشغيل سابق انقطع.
3. **إعادة بناء قاعدة البيانات:** `eopkg rebuild-db -y` يعيد بناء قواعد بيانات الحزم.
4. **الفحص:** `eopkg check` يتحقق من سلامة الحزم المثبتة.
5. **تحديث المستودع:** `eopkg update-repo -y` يحدّث فهرس المستودع.
6. **الترقية:** `eopkg upgrade -y` يرقّي الحزم المثبتة.
7. **الإزالة:** `eopkg rmo -y` (remove-orphans) يزيل الحزم اليتيمة التي لم تعد مطلوبة.
8. **تحديث Flatpak:** `flatpak update -y` يحدّث تطبيقات Flatpak المثبتة (وتُتخطّى هذه الخطوة إذا لم يكن Flatpak مثبتًا).

> **معالجة الأخطاء:** إذا فشلت إحدى خطوات `eopkg` يطبع السكربت اسم الخطوة التي فشلت ويتوقف برمز الخروج نفسه. أما خطوتا الفحص وFlatpak فتطبعان تحذيرًا فقط ويتابع السكربت، وإذا ظهر أي تحذير ينتهي السكربت برمز الخروج 2. وينتهي بالرمز 0 عند نجاح كل الخطوات.
> **الملخص:** يطبع السكربت في النهاية عدد الخطوات الناجحة، ومدة التشغيل، وهل يُستحسن إعادة التشغيل (يُكتشف عند ترقية حزمة النواة، أو عند وجود `/run/reboot-required`).

### المتطلبات

- نظام Solus
- Bash
- حساب مستخدم يملك صلاحيات `sudo` (ستُطلب منك كلمة المرور)
- Flatpak (اختياري؛ تُتخطّى خطوة Flatpak إذا لم يكن مثبتًا)

### التثبيت

```bash
git clone https://github.com/fahad4x4/Solus-Os-up-Date-System.git
cd Solus-Os-up-Date-System
chmod +x update.sh
```

### الاستخدام

شغّله بمستخدمك العادي، فالسكربت يطلب كلمة مرور `sudo` مرة واحدة ويستدعي `sudo` بنفسه لكل أمر (ويعمل أيضًا إذا شغّلته بصلاحيات root):

```bash
./update.sh
```

### الخيارات

| الخيار | المعنى |
| --- | --- |
| `-h`، `--help` | عرض الاستخدام والخروج |
| `-V`، `--version` | عرض إصدار السكربت والخروج |
| `-n`، `--dry-run` | طباعة كل أمر دون تنفيذ شيء، ولا يحتاج كلمة مرور |
| `-l FILE`، `--log FILE` | إضافة نسخة من الخرج إلى الملف |
| `-q`، `--quiet` | إظهار التحذيرات والأخطاء فقط (خرج الأوامر يبقى ظاهرًا) |

```bash
./update.sh --dry-run          # اعرف ما سيُنفَّذ بالضبط
./update.sh --log ~/solus-update.log
```

تُلغى الألوان تلقائيًا عند توجيه الخرج إلى ملف، أو عند ضبط `NO_COLOR`.

### رموز الخروج

| الرمز | المعنى |
| --- | --- |
| `0` | نجحت كل الخطوات |
| `2` | انتهى مع تحذير في خطوة اختيارية واحدة على الأقل |
| أي رمز آخر | رمز خروج الخطوة الفاشلة؛ ويتوقف السكربت عندها |

### هيكل المشروع

```
Solus-Os-up-Date-System/
├── update.sh    # سكربت الصيانة
└── README.md    # هذا الملف
```

### الرخصة

المشروع منشور برخصة [MIT](LICENSE). حقوق النشر © 2026 فهد الغثبر (Fahad ALGhathbar).

### المؤلف

**فهد الغثبر (Fahad ALGhathbar)**، على GitHub: [@fahad4x4](https://github.com/fahad4x4)

</div>
