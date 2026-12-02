# Presentation tools

The numbered SVG sources in `_slides` include the opening slides and feature
overviews, and can be exported as a full-bleed image-based PowerPoint. The
tools use PowerShell, Microsoft Edge, and the .NET SDK, with no Python,
Node.js, or package installation required.

## Build the SVG sources

From the repository root:

```powershell
.\_tools\build-slides.ps1
```

To regenerate only selected slides without touching the others:

```powershell
.\_tools\build-slides.ps1 -OnlySlides 1
```

Edit the content and layouts in `build-slides.ps1` and rerun it. It generates
`slide-01.svg` through `slide-13.svg`, embedding the fonts, BitBash logo,
Rock 'n' Roll edition artwork (`background.png` and `rocknroll.png`, title
slide only), Zure icon, speaker photo, and repository QR code from
`_resources`. Use
`-OnlySlides` with slide numbers to regenerate selected slides without
touching the others.

The slides have a 3840 x 2160 canvas and a 1920 x 1080 coordinate system. Keep
important content within the 100-unit horizontal margins and above the footer
at y=985. Use Agdasima 700 (rendered uppercase via the `heading` class) for
headings and Montserrat for body text. XML-escape text when editing the
generator.

### BitBash 2027 Rock 'n' Roll theme

Colors and fonts follow [bitbash.nl](https://www.bitbash.nl/) and its
Rock 'n' Roll edition artwork, and are defined at the top of
`build-slides.ps1`:

| Role | Value |
| --- | --- |
| Title slide | `background.png` (vinyl record in a nebula) faded into `#0d0719` on the left, with the `rocknroll.png` edition logo top right |
| Other backgrounds | `#0d0719` (radial glow to `#2b1248`), blurred nebula haze, seeded stars, bokeh stage lights in the margins, and a vinyl record in the bottom-right corner |
| Headings | Agdasima 700, uppercase, cream `#fdf3d7` with a grape `#a6519b` retro offset shadow |
| Labels / bullets / STS / previews | `#e459bb` pink; bullets are small vinyl records |
| LTS / RC | `#269bb9` cyan |
| Accent gradient | `#269bb9` to `#c248d6` to `#f924a1` |
| Body text / muted text / rules | `#f3ecf7` / `#b3a3cc` / `#3d2a5c` |
| Body | Montserrat (variable, Latin subset) |

The fonts in `_resources\fonts` are Latin-subset WOFF2 files from Google Fonts,
licensed under the SIL Open Font License (`Agdasima-OFL.txt`,
`Montserrat-OFL.txt`). `bitbash-logo.png` is the official white BitBash logo.

Slides 2 through 13 include the repository link, Zure icon, and slide number
in the footer; the title slide has no footer. Slide 4 shows the annual release
cadence and LTS/STS support durations from the
[Microsoft support policy](https://dotnet.microsoft.com/en-us/platform/support/policy/dotnet-core),
with .NET 11 marked as released and a "today" marker at December 2026.
Slide 5 shows all .NET 11 previews, release candidates, and the general
availability release on 10 November 2026, using release dates
from [Microsoft's release metadata](https://github.com/dotnet/core/blob/main/release-notes/11.0/releases.json),
verified on 2 December 2026. These dates are embedded in the generator so
building slides does not require network access.

Slides 6 through 12 list the
numbered example folders from `DotNet11AndCSharp15.slnx`, grouped and ordered
as in the solution, without feature details. Rebuild these slides after adding
or renaming examples in the solution.

## Regenerate the repository QR code

```powershell
dotnet run _tools\build-qrcode.cs
```

This file-based app uses the [QRCoder](https://www.nuget.org/packages/QRCoder)
package to write `_resources\qrcode.svg`: a rounded-module QR code (error
correction level H) for `https://github.com/Djohnnie/DotNet11-BitBash-2027`
with the GitHub mark in the centre. Pass a different URL and output path as
arguments to generate another code. Rebuild slides 3 and 13 afterwards.

## Export PowerPoint

```powershell
.\_tools\svg_to_pptx.ps1
```

The exporter collects numbered `slide-NN.svg` files, sorts them by name,
renders each at 3840 x 2160 using headless Edge, and writes
`DotNet11-BitBash-2027.pptx` at the repository root. The embedded PowerPoint
theme uses the BitBash color scheme with Agdasima and Montserrat as the
major and minor fonts. Rendering failures stop generation without replacing
an existing deck.

**The exported PowerPoint slides are images, not editable text or shapes.**
Edit the SVG source and export again.
