# ievred.github.io

## Local preview without Jekyll

Run these commands from the repository root in PowerShell:

```powershell
powershell -ExecutionPolicy Bypass -File tools\preview.ps1
powershell -ExecutionPolicy Bypass -File tools\preview.ps1 -Publications
```

Both commands regenerate the home and Publications previews in your temporary directory. The first opens the homepage; `-Publications` opens Publications instead. Use the Home and Publications navigation links to switch between them. Open the generated files, not the source `index.html` or an old `_preview_check.html` tab.

This is a static preview, not a Jekyll build. Individual news posts and the other internal pages are not rendered by the preview.