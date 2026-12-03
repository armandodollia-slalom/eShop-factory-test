#:project ../../src/Catalog.API/Catalog.API.csproj
using System.Reflection;
using eShop.Catalog.API;

// Prints the compiled value of a CatalogApi constant (args[0]) so specs assert the API's own text.
var field = typeof(CatalogApi).GetField(args[0], BindingFlags.Public | BindingFlags.NonPublic | BindingFlags.Static)
    ?? throw new ArgumentException($"CatalogApi has no constant named {args[0]}");
Console.Write(field.GetRawConstantValue());
