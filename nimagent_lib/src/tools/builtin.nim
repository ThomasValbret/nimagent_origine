## Built-in Tools Module
## Exports all built-in tools for the public SDK

import ./builtin/[echo, calculator, time, workspace, web_search, audio, mission_tool, companion_tool, neuroa_tool, browser_automation, ocr, gmail, obsidian, doc_reader, voice]

export echo
export calculator
export time
export workspace
export web_search
export audio
export mission_tool
export companion_tool
export neuroa_tool
export browser_automation
export ocr
export gmail
export obsidian
export doc_reader
export voice

# NOTE: computer_control.nim is available programmatically but not exported here
# because it contains OS-level automation (xdotool, scrot) that requires explicit
# opt-in and dangerous-permission setup. Import it directly if needed:
#   import nimagent/tools/builtin/computer_control
