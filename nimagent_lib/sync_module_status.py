import re
import os

def parse_module_status(ref_path):
    with open(ref_path, "r", encoding="utf-8") as f:
        content = f.read()

    lines = content.split('\n')
    sections = {}
    current_section = None
    header_lines = []
    
    i = 0
    while i < len(lines):
        line = lines[i]
        if line.startswith("### "):
            current_section = line.strip()
            sections[current_section] = []
            # Skip the table header
            i += 2
        elif current_section and line.startswith("| `"):
            sections[current_section].append(line)
        elif not current_section:
            if line.startswith("## Changelog"):
                break
            header_lines.append(line)
        i += 1
        
    return header_lines, sections, content.split("## Changelog")[1]

def parse_arborescence(arb_path):
    with open(arb_path, "r", encoding="utf-8") as f:
        content = f.read()
        
    files = []
    blocks = content.split("### Fichier : `")
    for block in blocks[1:]:
        lines = block.split('\n')
        filepath = lines[0].split('`')[0]
        files.append(filepath)
        
    return files

def main():
    ref_path = "docs/MODULE_STATUS.md"
    arb_path = "docs/arborescence_complete.md"
    
    header_lines, sections, changelog = parse_module_status(ref_path)
    arb_files = parse_arborescence(arb_path)
    
    # Filter to only src/ files
    arb_files = [f for f in arb_files if f.startswith("src/") and not f.startswith("src/examples/") and not f.startswith("src/lab/")]
    
    # Get existing files in the table
    existing_files = set()
    for sec, lines in sections.items():
        for line in lines:
            m = re.search(r'\| `(.*?)` \|', line)
            if m:
                existing_files.add(m.group(1))
                
    # Add missing files to layers
    for filepath in arb_files:
        if filepath not in existing_files:
            # Check if there is a blanket dir matching (like `src/memory/`)
            dir_match = False
            dir_path = "/".join(filepath.split("/")[:-1]) + "/"
            if dir_path in existing_files:
                pass # Already covered by blanket directory entry
            else:
                # Find appropriate section
                sec_name = "### Uncategorized"
                if "assistant/" in filepath:
                    sec_name = "### Layer 5 — Assistant Runtime"
                elif "contextual_safety_runtime/" in filepath:
                    sec_name = "### Layer 6 — Deep Harness"
                elif "memory/" in filepath:
                    sec_name = "### Layer 3 — Persistent Plural Memory"
                elif "providers/" in filepath:
                    sec_name = "### Providers"
                elif "validation/" in filepath:
                    sec_name = "### Validation"
                
                if sec_name not in sections:
                    sections[sec_name] = []
                    
                sections[sec_name].append(f"| `{filepath}` | **BETA** | Added from arborescence |")
                
    # Ensure sections have standard headers
    for sec in sections:
        sections[sec].sort()
        
    # Write output
    with open(ref_path, "w", encoding="utf-8") as f:
        f.write("\n".join(header_lines).strip() + "\n\n")
        
        for sec in sorted(sections.keys()):
            f.write(f"{sec}\n")
            f.write("| Module | Status | Notes |\n")
            f.write("|--------|--------|-------|\n")
            for line in sections[sec]:
                f.write(line + "\n")
            f.write("\n")
            
        f.write("## Changelog" + changelog)

if __name__ == "__main__":
    main()
