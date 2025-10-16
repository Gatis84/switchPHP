# 🧩 PHP Switcher (Symlink Edition)
**A lightweight Windows batch script to instantly switch between multiple PHP versions using symlinks/junctions.**

## ✨ Features
- 🔄 Instantly switch between PHP versions (`7.4`, `8.2`, `8.4`, etc.)
- 🪄 Uses **symlink (`mklink`)** or **junction** instead of copying files
- 🧠 Keeps a consistent path `C:\php\on` pointing to the active version
- 🧩 Works seamlessly with **VS Code** and **PhpStorm**
- ⚙️ Optionally updates IDE settings automatically (Cursor IDE support)
- 🚫 Administrator privileges not required (when Developer Mode is enabled)

## 📂 Folder Structure Example
```
C:\
 └── php\
     ├── 7.4\
     │    ├── php.exe
     │    └── php.ini
     ├── 8.2\
     │    ├── php.exe
     │    └── php.ini
     ├── 8.4\
     │    ├── php.exe
     │    └── php.ini
     └── on\   ← created automatically (symlink)
```

## ⚙️ Installation
1. Copy `switchphp.bat` to a folder in your system `PATH`, e.g.:
   ```
   C:\Windows\
   ```
   or keep it inside `C:\php` and call it from there.

2. Ensure your PHP versions are installed under `C:\php\`.

3. Optional: Enable **Windows Developer Mode**  
   This allows creating symlinks without Administrator privileges(with exceptions).
   - Settings → Privacy & Security → For Developers → Enable *Developer Mode*

## 🚀 Usage
Switch to a specific PHP version:
```bash
switchphp 8.2
```
Output example:
```
Switched to PHP 8.2

Active PHP version:
PHP 8.2.29 (cli) (built: Jul  1 2025 18:25:33) (NTS Visual C++ 2019 x64)
Copyright (c) The PHP Group
Zend Engine v4.2.29, Copyright (c) Zend Technologies
Done.
```

## 🧠 IDE Integration

### 🟦 VS Code
In your **Settings (JSON)** (Ctrl + Shift + P) file:
```json
"php.validate.executablePath": "C:\\php\\on\\php.exe"
```
> Now VS Code always uses the active PHP version (`C:\php\on`).

### 🟨 PhpStorm
1. Go to **File → Settings → PHP**
2. Add a new **CLI Interpreter**
3. Set the path to:
   ```
   C:\php\on\php.exe
   ```
4. PhpStorm automatically detects the active version.

## 🧰 Tips

### 🧩 Extension directory
To avoid issues like missing extensions (`openssl`, `pdo_firebird`, etc.),  
make sure your `php.ini` in each version contains:
```ini
extension_dir = "C:\php\on\ext"
```
This ensures PHP always loads extensions from the active version’s folder.

## ⚠️ Troubleshooting

| Problem | Cause | Fix |
|----------|--------|-----|
| **“Access is denied”** | No permission to create symlink | Run as **Administrator** or enable **Developer Mode** |
| **`mklink` not recognized** | Running in PowerShell | Use `cmd`, or prefix with `cmd /c` |
| **Missing extensions** | Wrong `extension_dir` path | Use `C:\php\on\ext` in `php.ini` |
| **php not recognized** | `C:\php\on` not in PATH | Add it manually or rerun script once |

## 🧪 Verify the switch
After switching:
```bash
php -v
```
You should see:
```
PHP 8.2.x (cli)
```

## 🧹 Optional Configuration
Inside the `.bat` file:
```bat
set "UPDATE_CURSOR_SETTINGS=false"
```
Change to `true` if you use **Cursor IDE** (not needed for VS Code or PhpStorm).

## 🧑‍💻 Author
- **Gatis84**
