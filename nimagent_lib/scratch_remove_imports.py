import re
import sys
import collections

warnings = """
/home/quentin/Work/nim/nimagent_lib/src/contextual_safety_runtime/runtime/proposal_nudger.nim(13, 38) Warning: imported and not used: 'json' [UnusedImport]
/home/quentin/Work/nim/nimagent_lib/src/contextual_safety_runtime/contextual_safety_runtime.nim(6, 120) Warning: imported and not used: 'promote_patch' [UnusedImport]
/home/quentin/Work/nim/nimagent_lib/src/contextual_safety_runtime/contextual_safety_runtime.nim(6, 62) Warning: imported and not used: 'sandbox_patch_apply' [UnusedImport]
/home/quentin/Work/nim/nimagent_lib/src/contextual_safety_runtime/contextual_safety_runtime.nim(6, 104) Warning: imported and not used: 'promotion_plan' [UnusedImport]
/home/quentin/Work/nim/nimagent_lib/src/contextual_safety_runtime/contextual_safety_runtime.nim(6, 33) Warning: imported and not used: 'patch_review' [UnusedImport]
/home/quentin/Work/nim/nimagent_lib/src/contextual_safety_runtime/contextual_safety_runtime.nim(16, 18) Warning: imported and not used: 'context_planner' [UnusedImport]
/home/quentin/Work/nim/nimagent_lib/src/contextual_safety_runtime/contextual_safety_runtime.nim(6, 47) Warning: imported and not used: 'patch_sandbox' [UnusedImport]
/home/quentin/Work/nim/nimagent_lib/src/contextual_safety_runtime/contextual_safety_runtime.nim(13, 18) Warning: imported and not used: 'context_patch_proposal_bridge' [UnusedImport]
/home/quentin/Work/nim/nimagent_lib/src/contextual_safety_runtime/contextual_safety_runtime.nim(9, 37) Warning: imported and not used: 'basic_memory' [UnusedImport]
/home/quentin/Work/nim/nimagent_lib/src/contextual_safety_runtime/contextual_safety_runtime.nim(5, 19) Warning: imported and not used: 'contextual_agent_runner' [UnusedImport]
/home/quentin/Work/nim/nimagent_lib/src/contextual_safety_runtime/contextual_safety_runtime.nim(6, 83) Warning: imported and not used: 'sandbox_test_runner' [UnusedImport]
/home/quentin/Work/nim/nimagent_lib/src/contextual_safety_runtime/contextual_safety_runtime.nim(6, 17) Warning: imported and not used: 'patch_proposal' [UnusedImport]
/home/quentin/Work/nim/nimagent_lib/src/memory/memory_commit_adapter.nim(4, 8) Warning: imported and not used: 'memory_write_gate' [UnusedImport]
/home/quentin/Work/nim/nimagent_lib/src/memory/memory_commit_adapter.nim(1, 22) Warning: imported and not used: 'strutils' [UnusedImport]
/home/quentin/Work/nim/nimagent_lib/src/assistant/mission_workspace.nim(1, 21) Warning: imported and not used: 'strutils' [UnusedImport]
/home/quentin/Work/nim/nimagent_lib/src/assistant/mission_plan.nim(1, 13) Warning: imported and not used: 'tables' [UnusedImport]
/home/quentin/Work/nim/nimagent_lib/src/assistant/approval_checkpoint.nim(1, 30) Warning: imported and not used: 'options' [UnusedImport]
/home/quentin/Work/nim/nimagent_lib/src/assistant/approval_checkpoint.nim(1, 20) Warning: imported and not used: 'strutils' [UnusedImport]
/home/quentin/Work/nim/nimagent_lib/src/assistant/assistant_mode_executor.nim(13, 69) Warning: imported and not used: 'context_types' [UnusedImport]
/home/quentin/Work/nim/nimagent_lib/src/assistant/assistant_mode_executor.nim(8, 18) Warning: imported and not used: 'memory_write_gate' [UnusedImport]
/home/quentin/Work/nim/nimagent_lib/src/assistant/assistant_mode_executor.nim(9, 18) Warning: imported and not used: 'memory_candidate' [UnusedImport]
/home/quentin/Work/nim/nimagent_lib/src/assistant/assistant_swarm_runtime.nim(5, 69) Warning: imported and not used: 'context_types' [UnusedImport]
/home/quentin/Work/nim/nimagent_lib/src/assistant/assistant_swarm_runtime.nim(4, 21) Warning: imported and not used: 'base' [UnusedImport]
/home/quentin/Work/nim/nimagent_lib/src/assistant/assistant_planner.nim(3, 8) Warning: imported and not used: 'assistant_mode_executor' [UnusedImport]
/home/quentin/Work/nim/nimagent_lib/src/assistant/assistant_planner.nim(6, 8) Warning: imported and not used: 'swarm_profiles' [UnusedImport]
/home/quentin/Work/nim/nimagent_lib/src/assistant/project_aware_planner.nim(3, 8) Warning: imported and not used: 'assistant_mode_executor' [UnusedImport]
/home/quentin/Work/nim/nimagent_lib/src/assistant/project_aware_planner.nim(1, 30) Warning: imported and not used: 'options' [UnusedImport]
/home/quentin/Work/nim/nimagent_lib/src/assistant/conversation_history.nim(1, 33) Warning: imported and not used: 'times' [UnusedImport]
/home/quentin/Work/nim/nimagent_lib/src/assistant/conversation_history.nim(1, 23) Warning: imported and not used: 'sequtils' [UnusedImport]
/home/quentin/Work/nim/nimagent_lib/src/assistant/assistant_config.nim(1, 23) Warning: imported and not used: 'strutils' [UnusedImport]
/home/quentin/Work/nim/nimagent_lib/src/assistant/assistant_config.nim(1, 33) Warning: imported and not used: 'options' [UnusedImport]
/home/quentin/Work/nim/nimagent_lib/src/assistant/swarm_invocation.nim(3, 8) Warning: imported and not used: 'assistant_mission' [UnusedImport]
/home/quentin/Work/nim/nimagent_lib/src/assistant/patch_observability.nim(2, 57) Warning: imported and not used: 'promotion_plan' [UnusedImport]
/home/quentin/Work/nim/nimagent_lib/src/assistant/patch_observability.nim(1, 32) Warning: imported and not used: 'sequtils' [UnusedImport]
/home/quentin/Work/nim/nimagent_lib/src/assistant/assistant_daemon.nim(6, 21) Warning: imported and not used: 'base' [UnusedImport]
/home/quentin/Work/nim/nimagent_lib/src/assistant/assistant_daemon.nim(5, 42) Warning: imported and not used: 'context_provider' [UnusedImport]
/home/quentin/Work/nim/nimagent_lib/src/assistant/assistant_daemon.nim(5, 19) Warning: imported and not used: 'personal_memory_store' [UnusedImport]
/home/quentin/Work/nim/nimagent_lib/src/assistant/assistant_cli_commands.nim(1, 47) Warning: imported and not used: 'sequtils' [UnusedImport]
/home/quentin/Work/nim/nimagent_lib/src/assistant/assistant_cli_commands.nim(1, 23) Warning: imported and not used: 'asyncdispatch' [UnusedImport]
/home/quentin/Work/nim/nimagent_lib/src/assistant/assistant_cli_commands.nim(2, 48) Warning: imported and not used: 'mission_workspace' [UnusedImport]
/home/quentin/Work/nim/nimagent_lib/src/assistant/assistant_session_manager.nim(1, 48) Warning: imported and not used: 'times' [UnusedImport]
/home/quentin/Work/nim/nimagent_lib/src/assistant/assistant_session_manager.nim(1, 55) Warning: imported and not used: 'os' [UnusedImport]
/home/quentin/Work/nim/nimagent_lib/src/assistant/assistant_session_manager.nim(1, 29) Warning: imported and not used: 'strutils' [UnusedImport]
/home/quentin/Work/nim/nimagent_lib/src/assistant/assistant_session_manager.nim(1, 39) Warning: imported and not used: 'options' [UnusedImport]
/home/quentin/Work/nim/nimagent_lib/src/assistant/project_context_views_api.nim(1, 28) Warning: imported and not used: 'json' [UnusedImport]
/home/quentin/Work/nim/nimagent_lib/src/assistant/assistant_http_server.nim(2, 26) Warning: imported and not used: 'assistant_cli_commands' [UnusedImport]
/home/quentin/Work/nim/nimagent_lib/src/assistant/assistant_http_server.nim(1, 61) Warning: imported and not used: 'cgi' [UnusedImport]
"""

# file -> line -> [imports]
to_remove = collections.defaultdict(lambda: collections.defaultdict(list))

for line in warnings.strip().split('\\n'):
    m = re.match(r"(.+)\((\d+), \d+\) Warning: imported and not used: '(.+)' \[UnusedImport\]", line)
    if m:
        path, linenum, imp = m.groups()
        to_remove[path][int(linenum)-1].append(imp)

for path, lines_to_imports in to_remove.items():
    try:
        with open(path, 'r') as f:
            content = f.readlines()
            
        for line_idx in sorted(lines_to_imports.keys(), reverse=True):
            line_str = content[line_idx]
            # Replace the imports. Nim imports look like `import std/[os, json]` or `import module1, module2`
            for imp in lines_to_imports[line_idx]:
                # replace imp, but deal with trailing commas or within brackets
                line_str = re.sub(r'\\b' + re.escape(imp) + r'\\b\s*,\s*', '', line_str)
                line_str = re.sub(r',\s*\\b' + re.escape(imp) + r'\\b', '', line_str)
                line_str = re.sub(r'\[\s*\\b' + re.escape(imp) + r'\\b\s*\]', '', line_str) # if it's the only one
                line_str = re.sub(r'\\b' + re.escape(imp) + r'\\b', '', line_str)
            
            # clean up empty std/[]
            line_str = re.sub(r'std/\[\s*\]\s*,?\s*', '', line_str)
            line_str = re.sub(r'import\s*,\s*', 'import ', line_str)
            line_str = re.sub(r'import\s*$', '', line_str)
            if not line_str.strip():
                content[line_idx] = ""
            else:
                content[line_idx] = line_str
                
        with open(path, 'w') as f:
            f.writelines(content)
            
        print("Fixed", path)
    except Exception as e:
        print("Failed", path, e)
