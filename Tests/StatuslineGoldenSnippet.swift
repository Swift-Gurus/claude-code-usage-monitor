import Foundation

/**
 solid-name: StatuslineGoldenSnippet
 solid-category: test-fixture
 solid-description: Holds the exact tracking snippet text the installer must keep writing into user statusline scripts.
 */
struct StatuslineGoldenSnippet {
    let startMarker = "# --- ClaudeUsageBar tracking v2 ---"
    let endMarker = "# --- end ClaudeUsageBar tracking ---"
    let legacyMarker = "# --- ClaudeUsageBar tracking ---"

    private let template = #"""
    # --- ClaudeUsageBar tracking v2 ---
    _CUB_COST=$(echo "$input" | jq -r '.cost.total_cost_usd // 0')
    _CUB_LA=$(echo "$input" | jq -r '.cost.total_lines_added // 0')
    _CUB_LR=$(echo "$input" | jq -r '.cost.total_lines_removed // 0')
    _CUB_MODEL=$(echo "$input" | jq -r '.model.display_name // "Claude"')
    _CUB_AGENT=$(echo "$input" | jq -r '.agent.name // ""')
    _CUB_CTX=$(echo "$input" | jq -r '.context_window.used_percentage // 0' | cut -d. -f1)
    _CUB_CTXWIN=$(echo "$input" | jq -r '.context_window.context_window_size // 0')
    _CUB_WDIR=$(echo "$input" | jq -r '.workspace.current_dir // ""')
    _CUB_SID=$(echo "$input" | jq -r '.session_id // ""')
    _CUB_DUR=$(echo "$input" | jq -r '.cost.total_duration_ms // 0')
    _CUB_ADUR=$(echo "$input" | jq -r '.cost.total_api_duration_ms // 0')
    _CUB_RL5H=$(echo "$input" | jq -r '.rate_limits.five_hour.used_percentage // empty')
    _CUB_RL5R=$(echo "$input" | jq -r '.rate_limits.five_hour.resets_at // empty')
    _CUB_RL7D=$(echo "$input" | jq -r '.rate_limits.seven_day.used_percentage // empty')
    _CUB_RL7R=$(echo "$input" | jq -r '.rate_limits.seven_day.resets_at // empty')
    _CUB_DIR="$HOME/.claude/usage"
    _CUB_TODAY=$(date +%Y-%m-%d)
    mkdir -p "$_CUB_DIR/$_CUB_TODAY"
    echo "$_CUB_COST $_CUB_LA $_CUB_LR $_CUB_MODEL" > "$_CUB_DIR/$_CUB_TODAY/$PPID.dat"
    _CUB_MF="$_CUB_DIR/$_CUB_TODAY/$PPID.models"
    _CUB_PREV=""; [ -f "$_CUB_MF" ] && _CUB_PREV=$(tail -1 "$_CUB_MF" | cut -f4-)
    [ "$_CUB_PREV" != "$_CUB_MODEL" ] && printf '%s\t%s\t%s\t%s\n' "$_CUB_COST" "$_CUB_LA" "$_CUB_LR" "$_CUB_MODEL" >> "$_CUB_MF"
    _CUB_RL=""
    [ -n "$_CUB_RL5H" ] && _CUB_RL="\"five_hour\":{\"used_pct\":$_CUB_RL5H,\"resets_at\":${_CUB_RL5R:-0}}"
    [ -n "$_CUB_RL7D" ] && { [ -n "$_CUB_RL" ] && _CUB_RL="$_CUB_RL,"; _CUB_RL="${_CUB_RL}\"seven_day\":{\"used_pct\":$_CUB_RL7D,\#
    \"resets_at\":${_CUB_RL7R:-0}}"; }
    [ -n "$_CUB_RL" ] && _CUB_RL=",\"rate_limits\":{$_CUB_RL}"
    cat > "$_CUB_DIR/$_CUB_TODAY/$PPID.agent.json.tmp" <<_CUB_EOF
    {"pid":$PPID,"model":"$_CUB_MODEL","agent_name":"$_CUB_AGENT","context_pct":$_CUB_CTX,"context_window":$_CUB_CTXWIN,"cost":$_CUB_COST,\#
    "lines_added":$_CUB_LA,"lines_removed":$_CUB_LR,"working_dir":"$_CUB_WDIR","session_id":"$_CUB_SID","duration_ms":$_CUB_DUR,\#
    "api_duration_ms":$_CUB_ADUR,"updated_at":$(date +%s)$_CUB_RL}
    _CUB_EOF
    mv "$_CUB_DIR/$_CUB_TODAY/$PPID.agent.json.tmp" "$_CUB_DIR/$_CUB_TODAY/$PPID.agent.json"
    # --- end ClaudeUsageBar tracking ---
    """#

    func text(usageDir: String) -> String {
        template.replacingOccurrences(of: "$HOME/.claude/usage", with: usageDir)
    }
}
