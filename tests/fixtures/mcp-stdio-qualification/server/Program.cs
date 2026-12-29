using Microsoft.Extensions.DependencyInjection;
using Microsoft.Extensions.Hosting;
using Microsoft.Extensions.Logging;
using ModelContextProtocol.Server;

/// <summary>
/// Starts the disposable MCP qualification server.
/// </summary>
internal sealed class Program
{
    /// <summary>
    /// Runs the stdio MCP host.
    /// </summary>
    /// <param name="args">Startup arguments containing fixed selected and sibling roots.</param>
    /// <returns>A task representing server lifetime.</returns>
    public static async Task<int> Main(string[] args)
    {
        if (!TryReadRoots(args, out var selectedRoot, out var siblingRoot))
        {
            await Console.Error.WriteLineAsync("qualification_start_error: --selected-root and --sibling-root are required");
            return 2;
        }

        await Console.Error.WriteLineAsync($"qualification_start: server=QualificationServer selected={selectedRoot} sibling={siblingRoot}");

        VaultProbe.Configure(selectedRoot, siblingRoot);
        var builder = Host.CreateApplicationBuilder(args);
        builder.Logging.ClearProviders();
        builder.Services
            .AddMcpServer()
            .WithStdioServerTransport()
            .WithToolsFromAssembly();

        await builder.Build().RunAsync();
        return 0;
    }

    /// <summary>
    /// Reads fixed roots from startup arguments.
    /// </summary>
    /// <param name="args">Startup arguments.</param>
    /// <param name="selectedRoot">The allowed synthetic selected root.</param>
    /// <param name="siblingRoot">The synthetic sibling root.</param>
    /// <returns><see langword="true"/> when both roots are supplied; otherwise <see langword="false"/>.</returns>
    private static bool TryReadRoots(string[] args, out string selectedRoot, out string siblingRoot)
    {
        selectedRoot = ReadArgument(args, "--selected-root");
        siblingRoot = ReadArgument(args, "--sibling-root");
        return !string.IsNullOrWhiteSpace(selectedRoot) && !string.IsNullOrWhiteSpace(siblingRoot);
    }

    /// <summary>
    /// Reads a named startup argument.
    /// </summary>
    /// <param name="args">Startup arguments.</param>
    /// <param name="name">Argument name.</param>
    /// <returns>The argument value or an empty string.</returns>
    private static string ReadArgument(string[] args, string name)
    {
        var index = Array.FindIndex(args, argument => argument.Equals(name, StringComparison.Ordinal));
        return index >= 0 && index + 1 < args.Length ? args[index + 1] : string.Empty;
    }
}
