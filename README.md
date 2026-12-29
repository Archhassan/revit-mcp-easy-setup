# Revit MCP 2027 Easy Setup

A small setup helper by **[Hassan](https://github.com/Archhassan)** that installs the [Revit MCP add-in by LuDattilo](https://github.com/LuDattilo/revit-mcp-server) on **Revit 2027** and links it to Claude Desktop.

[العربية](#العربية)

> [!IMPORTANT]
> The connector itself is not Hassan's work. It belongs to [LuDattilo/revit-mcp-server](https://github.com/LuDattilo/revit-mcp-server) and the projects before it. Hassan's addition is the helper in this repository: install, link and uninstall.

## Why this exists

The original project supports Revit 2027 in its source code, but its v2.2.1 release has no ready-made file for 2027, so you have to build it yourself. This helper does that for you. The repository stays small because it downloads the original from its own page instead of keeping a copy.

## What you need

- Windows 10 or 11, 64-bit, with Revit 2027
- [.NET 10 SDK](https://dotnet.microsoft.com/download/dotnet/10.0)
- [Claude Desktop](https://claude.ai/download)
- An internet connection during installation

## Install

1. Choose **Code > Download ZIP** on this page and extract it.
2. Save your work and close Revit.
3. Run `INSTALL.bat` and wait for `DONE`.
4. Quit Claude Desktop from its icon near the clock, then run `CONNECT.bat`.
5. Open Revit 2027, go to **Add-Ins** and press **Revit MCP Switch**.
6. Open Claude Desktop and ask it something about your open model.

An earlier version of the add-in is moved to a `backup-...` folder beside the scripts. `CONNECT.bat` keeps your other Claude settings and saves a copy of the settings file before changing it.

## Safety

> [!WARNING]
> Through this connector Claude can change your model, and it can run code inside Revit if you allow it. Work on a copy of your file, and review each action before you approve it.

The helper switches off seven commands that delete things or run code: `send_code_to_revit`, `delete_element`, `delete_selection`, `delete_schedule`, `delete_workset`, `purge_unused` and `wipe_empty_tags`. `CONNECT.bat` asks whether to turn on `send_code_to_revit`; answer `N` if you are not sure. The others can be turned on in the add-in's **Settings** in Revit.

Downloads are fixed to version 2.2.1 of the original project, and the ready-made server file is checked against a known fingerprint (SHA-256).

## Uninstall

Close Revit and run `UNINSTALL.bat`. Then remove the `revit-mcp` entry from Claude Desktop under **Settings > Developer > Edit Config**.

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

أداة صغيرة من إعداد **[حسن](https://github.com/Archhassan)** تثبّت [موصل Revit MCP من LuDattilo](https://github.com/LuDattilo/revit-mcp-server) على **Revit 2027** وتربطه ببرنامج Claude Desktop.

**الموصل نفسه ليس من عمل حسن**، بل هو لمشروع [LuDattilo/revit-mcp-server](https://github.com/LuDattilo/revit-mcp-server) والمشاريع التي سبقته. إضافة حسن هي أداة التنصيب والربط والإزالة الموجودة هنا.

### لماذا هذه الأداة؟

المشروع الأصلي يدعم Revit 2027 في الكود، لكن إصداره 2.2.1 لا يحتوي ملفاً جاهزاً لنسخة 2027، فيحتاج المستخدم أن يبنيه بنفسه. هذه الأداة تقوم بذلك عنه. وهي خفيفة لأنها تنزّل الأصل من صفحته ولا تحتفظ بنسخة منه.

### المتطلبات

- ويندوز 10 أو 11 (64 بت) مع Revit 2027
- [.NET 10 SDK](https://dotnet.microsoft.com/download/dotnet/10.0)
- [Claude Desktop](https://claude.ai/download)
- اتصال بالإنترنت أثناء التنصيب

### التنصيب

1. من هذه الصفحة اختر **Code** ثم **Download ZIP**، وفك الضغط.
2. احفظ عملك وأغلق Revit.
3. شغّل `INSTALL.bat` وانتظر كلمة `DONE`.
4. أغلق Claude Desktop من أيقونته قرب الساعة، ثم شغّل `CONNECT.bat`.
5. افتح Revit 2027، ومن تبويب **Add-Ins** اضغط **Revit MCP Switch**.
6. افتح Claude Desktop واسأله عن الملف المفتوح.

### تنبيه مهم

يستطيع Claude عبر هذا الموصل تعديل ملفك، ويستطيع تشغيل كود داخل Revit إذا سمحت بذلك. اعمل على نسخة من الملف، وراجع كل خطوة قبل الموافقة عليها.

توقف الأداة سبعة أوامر للحذف وتشغيل الكود. يسألك `CONNECT.bat` عن تفعيل أمر تشغيل الكود، فأجب `N` إذا لم تكن متأكداً. ويمكن تفعيل الباقي من **Settings** الخاصة بالموصل داخل Revit.

### الإزالة

أغلق Revit وشغّل `UNINSTALL.bat`، ثم احذف `revit-mcp` من إعدادات Claude Desktop في **Settings > Developer > Edit Config**.

### الحقوق

- **أداة التنصيب:** [حسن (@Archhassan)](https://github.com/Archhassan)، بمساعدة Claude، برخصة [MIT](LICENSE).
- **الموصل والإضافة:** أصحاب المشروع الأصلي المذكورون أعلاه، برخصة [MIT](THIRD-PARTY-LICENSE.txt).

</div>
