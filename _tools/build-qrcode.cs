#!/usr/bin/env dotnet
#:package QRCoder@1.6.0

// Generates _resources\qrcode.svg: a rounded-module QR code for the repository
// URL with the GitHub mark in the centre. Run from anywhere:
//   dotnet run _tools\build-qrcode.cs
// Optional arguments: [url] [output path]

using System.Globalization;
using System.Text;
using QRCoder;

var url = args.Length > 0 ? args[0] : "https://github.com/Djohnnie/DotNet11-BitBash-2027";
var toolsDir = FindToolsDirectory();
var resources = Path.Combine(toolsDir, "..", "_resources");
var output = args.Length > 1 ? args[1] : Path.Combine(resources, "qrcode.svg");

using var generator = new QRCodeGenerator();
using var data = generator.CreateQrCode(url, QRCodeGenerator.ECCLevel.H);

var matrix = data.ModuleMatrix;
const int quietZone = 4;
var size = matrix.Count - 2 * quietZone;
const int canvas = 1024;
const double margin = 96;
var cell = (canvas - 2 * margin) / size;
const string dark = "#121838";
const string light = "#ffffff";

bool IsDark(int x, int y) => x >= 0 && y >= 0 && x < size && y < size && matrix[y + quietZone][x + quietZone];
bool IsFinder(int x, int y) => (x < 7 && y < 7) || (x >= size - 7 && y < 7) || (x < 7 && y >= size - 7);

// Reserve the centre for the GitHub mark; ECC level H tolerates the hidden modules.
var logoModules = (int)Math.Round(size * 0.24);
if (logoModules % 2 != size % 2) logoModules++;
var logoStart = (size - logoModules) / 2;
bool IsLogo(int x, int y) => x >= logoStart && y >= logoStart && x < logoStart + logoModules && y < logoStart + logoModules;

var svg = new StringBuilder();
svg.Append(CultureInfo.InvariantCulture, $"<?xml version=\"1.0\" encoding=\"utf-8\" ?>\n");
svg.Append(CultureInfo.InvariantCulture, $"<svg xmlns=\"http://www.w3.org/2000/svg\" width=\"{canvas}\" height=\"{canvas}\" viewBox=\"0 0 {canvas} {canvas}\">\n");
svg.Append(CultureInfo.InvariantCulture, $"<rect width=\"{canvas}\" height=\"{canvas}\" rx=\"64\" fill=\"{light}\"/>\n");
svg.Append(CultureInfo.InvariantCulture, $"<g fill=\"{dark}\" stroke=\"{dark}\" stroke-width=\"0.6\">\n");

var radius = cell * 0.5;
for (var y = 0; y < size; y++)
{
    for (var x = 0; x < size; x++)
    {
        if (!IsDark(x, y) || IsFinder(x, y) || IsLogo(x, y)) continue;
        var px = margin + x * cell;
        var py = margin + y * cell;
        // Round only the corners that are not connected to a dark neighbour.
        var tl = !IsDark(x - 1, y) && !IsDark(x, y - 1) ? radius : 0;
        var tr = !IsDark(x + 1, y) && !IsDark(x, y - 1) ? radius : 0;
        var br = !IsDark(x + 1, y) && !IsDark(x, y + 1) ? radius : 0;
        var bl = !IsDark(x - 1, y) && !IsDark(x, y + 1) ? radius : 0;
        svg.Append(CultureInfo.InvariantCulture, $"<path d=\"{RoundedRect(px, py, cell, cell, tl, tr, br, bl)}\"/>\n");
    }
}

foreach (var (fx, fy) in new[] { (0, 0), (size - 7, 0), (0, size - 7) })
{
    var px = margin + fx * cell;
    var py = margin + fy * cell;
    var outer = 7 * cell;
    svg.Append(CultureInfo.InvariantCulture, $"<path fill-rule=\"evenodd\" d=\"{RoundedRect(px, py, outer, outer, cell * 2, cell * 2, cell * 2, cell * 2)} {RoundedRect(px + cell, py + cell, 5 * cell, 5 * cell, cell * 1.4, cell * 1.4, cell * 1.4, cell * 1.4)}\"/>\n");
    svg.Append(CultureInfo.InvariantCulture, $"<path d=\"{RoundedRect(px + 2 * cell, py + 2 * cell, 3 * cell, 3 * cell, cell * 0.9, cell * 0.9, cell * 0.9, cell * 0.9)}\"/>\n");
}
svg.Append("</g>\n");

// GitHub mark (Octicon) scaled into the reserved centre.
var logoBox = logoModules * cell;
var logoSize = logoBox * 0.9;
var logoOffset = margin + logoStart * cell + (logoBox - logoSize) / 2;
var scale = logoSize / 24;
svg.Append(CultureInfo.InvariantCulture, $"<g transform=\"translate({logoOffset:0.###} {logoOffset:0.###}) scale({scale:0.####})\" fill=\"{dark}\">");
svg.Append("<path d=\"M10.226 17.284c-2.965-.36-5.054-2.493-5.054-5.256 0-1.123.404-2.336 1.078-3.144-.292-.741-.247-2.314.09-2.965.898-.112 2.111.36 2.83 1.01.853-.269 1.752-.404 2.853-.404 1.1 0 1.999.135 2.807.382.696-.629 1.932-1.1 2.83-.988.315.606.36 2.179.067 2.942.72.854 1.101 2 1.101 3.167 0 2.763-2.089 4.852-5.098 5.234.763.494 1.28 1.572 1.28 2.807v2.336c0 .674.561 1.056 1.235.786 4.066-1.55 7.255-5.615 7.255-10.646C23.5 6.188 18.334 1 11.978 1 5.62 1 .5 6.188.5 12.545c0 4.986 3.167 9.12 7.435 10.669.606.225 1.19-.18 1.19-.786V20.63a2.9 2.9 0 0 1-1.078.224c-1.483 0-2.359-.808-2.987-2.313-.247-.607-.517-.966-1.034-1.033-.27-.023-.359-.135-.359-.27 0-.27.45-.471.898-.471.652 0 1.213.404 1.797 1.235.45.651.921.943 1.483.943.561 0 .92-.202 1.437-.719.382-.381.674-.718.944-.943\"/>");
svg.Append("</g>\n</svg>\n");

File.WriteAllText(output, svg.ToString(), new UTF8Encoding(false));
Console.WriteLine($"{url} -> {Path.GetFullPath(output)} ({size}x{size} modules)");

static string RoundedRect(double x, double y, double w, double h, double tl, double tr, double br, double bl)
{
    var c = CultureInfo.InvariantCulture;
    return string.Create(c, $"M{x + tl:0.##} {y:0.##}H{x + w - tr:0.##}A{tr:0.##} {tr:0.##} 0 0 1 {x + w:0.##} {y + tr:0.##}V{y + h - br:0.##}A{br:0.##} {br:0.##} 0 0 1 {x + w - br:0.##} {y + h:0.##}H{x + bl:0.##}A{bl:0.##} {bl:0.##} 0 0 1 {x:0.##} {y + h - bl:0.##}V{y + tl:0.##}A{tl:0.##} {tl:0.##} 0 0 1 {x + tl:0.##} {y:0.##}Z");
}

static string FindToolsDirectory()
{
    // File-based apps compile from a temp directory, so locate _tools from the source path instead.
    var source = SourcePath();
    return Path.GetDirectoryName(source)!;

    static string SourcePath([System.Runtime.CompilerServices.CallerFilePath] string path = "") => path;
}
