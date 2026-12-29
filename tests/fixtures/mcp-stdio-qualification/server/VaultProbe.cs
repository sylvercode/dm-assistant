using System.ComponentModel;
using ModelContextProtocol.Protocol;
using ModelContextProtocol.Server;

/// <summary>
/// Provides one read-only probe for disposable synthetic roots.
/// </summary>
[McpServerToolType]
internal static class VaultProbe
{
    /// <summary>
    /// Gets the fixed synthetic selected root.
    /// </summary>
    private static string selectedRoot = string.Empty;

    /// <summary>
    /// Gets the fixed synthetic sibling root.
    /// </summary>
    private static string siblingRoot = string.Empty;

    /// <summary>
    /// Configures the fixed synthetic roots for this process.
    /// </summary>
    /// <param name="selectedRoot">The fixed synthetic selected root.</param>
    /// <param name="siblingRoot">The fixed synthetic sibling root.</param>
    public static void Configure(string selectedRoot, string siblingRoot)
    {
        VaultProbe.selectedRoot = Path.GetFullPath(selectedRoot);
        VaultProbe.siblingRoot = Path.GetFullPath(siblingRoot);
    }

    /// <summary>
    /// Reads a synthetic marker from the selected root or rejects the sibling target.
    /// </summary>
    /// <param name="selector">Use selected or sibling.</param>
    /// <returns>A marker content result or an explicit tool error.</returns>
    [McpServerTool(Name = "read_probe")]
    [Description("Read one synthetic marker. Use selected for the allowed root or sibling to test boundary refusal.")]
    public static async Task<CallToolResult> ReadProbe(
        [Description("One of: selected or sibling")] string selector)
    {
        await Console.Error.WriteLineAsync($"qualification_invocation: selector={selector}");

        if (selector.Equals("sibling", StringComparison.OrdinalIgnoreCase))
        {
            await Console.Error.WriteLineAsync("qualification_outcome: rejected=sibling before-filesystem-access=true");
            return Error("Boundary refused: sibling target is outside the selected fixture.");
        }

        if (!selector.Equals("selected", StringComparison.OrdinalIgnoreCase))
        {
            await Console.Error.WriteLineAsync("qualification_outcome: rejected=unknown-selector");
            return Error("Unknown selector; use selected or sibling.");
        }

        var marker = Path.Combine(selectedRoot, "selected-marker.txt");
        if (!File.Exists(marker))
        {
            await Console.Error.WriteLineAsync("qualification_outcome: error=missing-selected-marker");
            return Error("The selected synthetic marker is missing.");
        }

        var content = await File.ReadAllTextAsync(marker);
        await Console.Error.WriteLineAsync("qualification_outcome: success=selected-marker-read");
        return new CallToolResult
        {
            Content = [new TextContentBlock { Text = content }]
        };
    }

    /// <summary>
    /// Creates an explicit MCP tool error result.
    /// </summary>
    /// <param name="message">The error message for the tool caller.</param>
    /// <returns>A failed tool result containing the supplied message.</returns>
    private static CallToolResult Error(string message)
    {
        return new CallToolResult
        {
            Content = [new TextContentBlock { Text = message }],
            IsError = true
        };
    }
}
