# Revit MCP Easy Setup (2023 to 2027)

A small setup helper by **[Hassan](https://github.com/Archhassan)** that installs the [Revit MCP add-in by LuDattilo](https://github.com/LuDattilo/revit-mcp-server) on **Revit 2023 to 2027** and links it to Claude Desktop.

[العربية](#العربية)

> [!IMPORTANT]
> The connector itself is not Hassan's work. It belongs to [LuDattilo/revit-mcp-server](https://github.com/LuDattilo/revit-mcp-server) and the projects before it. Hassan's addition is the helper in this repository: install, link, go back and uninstall.

## Why this exists

The original project supports Revit 2023 to 2027. Its v2.2.1 release has ready-made files for 2023 to 2026, but not for 2027, so for 2027 you have to build it yourself. This helper does it all the same way for you: it downloads the ready-made file, or builds the add-in for 2027. The repository stays small because it downloads the original from its own page instead of keeping a copy.

## What you need

- Windows 10 or 11, 64-bit, with Revit 2023, 2024, 2025, 2026 or 2027
- For Revit 2027 only: [.NET 10 SDK](https://dotnet.microsoft.com/download/dotnet/10.0)
- [Claude Desktop](https://claude.ai/download)
- An internet connection during installation

> [!NOTE]
> Tried so far on Revit 2026 and 2027. The files for 2023 to 2025 come from the original project in the same way, but this helper has not been tried on those versions yet.

## Install

1. Choose **Code > Download ZIP** on this page and extract it.
2. Save your work and close the Revit version you want to install for. Other versions may stay open.
3. Run `INSTALL.bat`, type the Revit version if it asks, and wait for `DONE`.
4. Quit Claude Desktop from its icon near the clock, then run `CONNECT.bat`.
5. Open Revit, go to **Add-Ins** and press **Revit MCP Switch** once. It should say **Open Server**; if it says **Close Server**, press it again. The small **MCP Server** panel is not the switch.
6. Open Claude Desktop and ask it something about your open model.

To add another Revit version, run `INSTALL.bat` again and choose it. Each version is separate, and one Claude link serves them all. Each time Revit starts, the add-in itself points that link to the version you just opened and keeps a copy of the old Claude settings.

An earlier version of the add-in is kept in `%LOCALAPPDATA%\RevitMcpEasySetup\backups`. To go back to it, close that Revit version and run `RESTORE.bat`. `CONNECT.bat` keeps your other Claude settings and saves a copy of the settings file before changing it.

## Two Revit versions open together

Claude works with one Revit at a time. Turn on **Revit MCP Switch** only in the version you want to use, and turn it off in the other one first.

## Safety

> [!WARNING]
> Through this connector Claude can change your model, and it can run code inside Revit if you allow it. Work on a copy of your file, and review each action before you approve it.

The helper switches off seven commands that delete things or run code: `send_code_to_revit`, `delete_element`, `delete_selection`, `delete_schedule`, `delete_workset`, `purge_unused` and `wipe_empty_tags`. `CONNECT.bat` asks whether to turn on `send_code_to_revit`; answer `N` if you are not sure. The others can be turned on in the add-in's **Settings** in Revit.

Downloads are fixed to version 2.2.1 of the original project, and the ready-made files are checked against known fingerprints (SHA-256).

## Uninstall

Close Revit and run `UNINSTALL.bat`. If the add-in is still installed for another version, close Claude Desktop and run `CONNECT.bat`. If not, remove the `revit-mcp` entry from Claude Desktop under **Settings > Developer > Edit Config**.

## If something fails

- The build stopped: read `build-log.txt` beside the scripts.
- Claude does not see Revit: check that **Revit MCP Switch** is on, then run `CONNECT.bat` again.
- A problem in the connector's own tools: see the [original project](https://github.com/LuDattilo/revit-mcp-server/issues).

## Credits and licence

- **Setup helper:** [Hassan (@Archhassan)](https://github.com/Archhassan), made with the help of Claude. [MIT](LICENSE).
- **Connector and Revit add-in:** Luigi Dattilo ([LuDattilo](https://github.com/LuDattilo/revit-mcp-server)), Bobby Galli (sparx-fire), the [mcp-servers-for-revit](https://github.com/mcp-servers-for-revit/mcp-servers-for-revit) contributors and Roman Zarkhin. [MIT](THIRD-PARTY-LICENSE.txt).

This is an independent project, not affiliated with Autodesk or Anthropic.

---

<div dir="rtl">

## العربية

أداة صغيرة من إعداد **[حسن](https://github.com/Archhassan)** تثبّت [موصل Revit MCP من LuDattilo](https://github.com/LuDattilo/revit-mcp-server) على **Revit من 2023 إلى 2027** وتربطه ببرنامج Claude Desktop.

**الموصل نفسه ليس من عمل حسن**، بل هو لمشروع [LuDattilo/revit-mcp-server](https://github.com/LuDattilo/revit-mcp-server) والمشاريع التي سبقته. إضافة حسن هي أداة التنصيب والربط والاسترجاع والإزالة الموجودة هنا.

### لماذا هذه الأداة؟

المشروع الأصلي يدعم Revit من 2023 إلى 2027. إصداره 2.2.1 فيه ملفات جاهزة من 2023 إلى 2026، ولا يوجد فيه ملف جاهز لنسخة 2027، فيحتاج المستخدم أن يبنيه بنفسه. هذه الأداة تقوم بكل ذلك عنه: تنزّل الملف الجاهز، أو تبني نسخة 2027. وهي خفيفة لأنها تنزّل الأصل من صفحته ولا تحتفظ بنسخة منه.

### المتطلبات

- ويندوز 10 أو 11 (64 بت) مع Revit 2023 أو 2024 أو 2025 أو 2026 أو 2027
- لنسخة 2027 فقط: [.NET 10 SDK](https://dotnet.microsoft.com/download/dotnet/10.0)
- [Claude Desktop](https://claude.ai/download)
- اتصال بالإنترنت أثناء التنصيب

**ملاحظة:** جُرّبت الأداة حتى الآن على Revit 2026 و2027. ملفات 2023 إلى 2025 تأتي من المشروع الأصلي بالطريقة نفسها، لكن الأداة لم تُجرَّب على هذه النسخ بعد.

### التنصيب

1. من هذه الصفحة اختر **Code** ثم **Download ZIP**، وفك الضغط.
2. احفظ عملك وأغلق نسخة Revit التي تريد التنصيب عليها. يمكن أن تبقى النسخ الأخرى مفتوحة.
3. شغّل `INSTALL.bat`، واكتب رقم النسخة إذا سألك، وانتظر كلمة `DONE`.
4. أغلق Claude Desktop من أيقونته قرب الساعة، ثم شغّل `CONNECT.bat`.
5. افتح Revit، ومن تبويب **Add-Ins** اضغط **Revit MCP Switch** مرة واحدة. يجب أن تظهر رسالة **Open Server**، وإذا ظهرت **Close Server** فاضغطه مرة أخرى. اللوحة الصغيرة **MCP Server** ليست زر التشغيل.
6. افتح Claude Desktop واسأله عن الملف المفتوح.

لإضافة نسخة أخرى شغّل `INSTALL.bat` مرة ثانية واخترها. كل نسخة منفصلة عن الأخرى، وربط واحد مع Claude يكفي للجميع. وعند كل تشغيل لبرنامج Revit يحوّل الموصل هذا الربط بنفسه إلى النسخة التي فتحتها، ويحفظ نسخة من إعدادات Claude القديمة.

**الرجوع إلى النسخة السابقة:** أغلق نسخة Revit وشغّل `RESTORE.bat`.

**إذا كانت نسختان مفتوحتين معاً:** يعمل Claude مع نسخة واحدة في كل مرة. شغّل **Revit MCP Switch** في النسخة التي تريدها فقط، وأطفئه في الأخرى أولاً.

### تنبيه مهم

يستطيع Claude عبر هذا الموصل تعديل ملفك، ويستطيع تشغيل كود داخل Revit إذا سمحت بذلك. اعمل على نسخة من الملف، وراجع كل خطوة قبل الموافقة عليها.

توقف الأداة سبعة أوامر للحذف وتشغيل الكود. يسألك `CONNECT.bat` عن تفعيل أمر تشغيل الكود، فأجب `N` إذا لم تكن متأكداً. ويمكن تفعيل الباقي من **Settings** الخاصة بالموصل داخل Revit.

### الإزالة

أغلق Revit وشغّل `UNINSTALL.bat`. إذا بقي الموصل منصّباً على نسخة أخرى فأغلق Claude Desktop وشغّل `CONNECT.bat`، وإلا فاحذف `revit-mcp` من إعدادات Claude Desktop في **Settings > Developer > Edit Config**.

### الحقوق

- **أداة التنصيب:** [حسن (@Archhassan)](https://github.com/Archhassan)، بمساعدة Claude، برخصة [MIT](LICENSE).
- **الموصل والإضافة:** أصحاب المشروع الأصلي المذكورون أعلاه، برخصة [MIT](THIRD-PARTY-LICENSE.txt).

</div>
