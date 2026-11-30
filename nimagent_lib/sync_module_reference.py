import re
import os

def parse_module_reference(ref_path):
    with open(ref_path, "r", encoding="utf-8") as f:
        content = f.read()

    sections = {} # { "1. Core": [ {"file": "src/messages.nim", "content": "..."} ] }
    current_section = None
    current_file = None
    file_content = []
    
    lines = content.split('\n')
    header_lines = []
    
    i = 0
    while i < len(lines):
        line = lines[i]
        if line.startswith("## ") and not line.startswith("### "):
            if current_file:
                sections[current_section].append({"file": current_file, "content": "\n".join(file_content)})
                current_file = None
                file_content = []
            current_section = line.strip()
            sections[current_section] = []
        elif line.startswith("### `src/"):
            if current_file:
                sections[current_section].append({"file": current_file, "content": "\n".join(file_content)})
                file_content = []
            
            m = re.match(r'### `([^`]+)`', line)
            if m:
                current_file = m.group(1)
            else:
                current_file = line.strip()
            file_content = []
        else:
            if current_file:
                file_content.append(line)
            elif not current_section:
                header_lines.append(line)
        i += 1
        
    if current_file:
        sections[current_section].append({"file": current_file, "content": "\n".join(file_content)})
        
    return header_lines, sections

def parse_arborescence(arb_path):
    with open(arb_path, "r", encoding="utf-8") as f:
        content = f.read()
        
    files = {}
    blocks = content.split("### Fichier : `")
    for block in blocks[1:]:
        lines = block.split('\n')
        filepath = lines[0].split('`')[0]
        
        types = []
        funcs = []
        
        mode = None
        for line in lines[1:]:
            line = line.strip()
            if line.startswith("**Classes / Types :**"):
                mode = "types"
            elif line.startswith("**Fonctions :**"):
                mode = "funcs"
            elif line.startswith("**Imports :**"):
                mode = None
            elif line.startswith("---"):
                break
            elif line.startswith("- `") and mode == "types":
                t = line.split("`")[1]
                types.append(t)
            elif line.startswith("- `") and mode == "funcs":
                m = re.match(r'- `(.*?) return (.*?)`', line)
                if m:
                    funcs.append(f"{m.group(1)}: {m.group(2)}")
                else:
                    funcs.append(line.split("`")[1])
                    
        files[filepath] = {"types": types, "funcs": funcs}
        
    return files

def main():
    ref_path = "docs/reference/MODULE_REFERENCE.md"
    arb_path = "docs/arborescence_complete.md"
    
    header_lines, sections = parse_module_reference(ref_path)
    arb_files = parse_arborescence(arb_path)
    
    # Filter to only src/ files
    arb_files = {k: v for k, v in arb_files.items() if k.startswith("src/") and not k.startswith("src/examples/") and not k.startswith("src/lab/")}
    
    # Build flat dictionary of existing file contents
    existing_files = {}
    for sec, files in sections.items():
        if sec.startswith("## Annexe"): continue
        for f in files:
            existing_files[f["file"]] = f["content"]
            
    # Function to generate content for a new file
    def generate_new_file_content(filepath, info):
        content = "- **Statut** : 🟡 Alpha\n"
        if info["types"]:
            content += "- **Types** :\n"
            for t in info["types"]:
                content += f"  - `{t}*`\n"
        if info["funcs"]:
            content += "- **Procs** :\n"
            for f in info["funcs"]:
                content += f"  - `{f}`\n"
        return content

    # Group arb files by directory to map to sections
    def get_section_name(filepath):
        parts = filepath.split('/')
        if len(parts) == 2:
            return "## 1. Core" # src/foo.nim
        else:
            dir_name = parts[1].replace('_', ' ').title()
            return f"## {dir_name}"

    # Rebuild sections based on arb_files
    new_sections = {}
    
    # Pre-populate custom sections from existing structure if we want to keep them,
    # but we can also just map dynamically.
    for filepath, info in arb_files.items():
        sec_name = get_section_name(filepath)
        if sec_name not in new_sections:
            new_sections[sec_name] = []
            
        if filepath in existing_files:
            new_sections[sec_name].append({"file": filepath, "content": existing_files[filepath]})
        else:
            new_sections[sec_name].append({"file": filepath, "content": generate_new_file_content(filepath, info)})

    # Sort sections
    # Ensure "Core" is first, others alphabetical
    sorted_sections = sorted(new_sections.keys())
    if "## 1. Core" in sorted_sections:
        sorted_sections.remove("## 1. Core")
        sorted_sections.insert(0, "## 1. Core")
        
    # Write output
    with open(ref_path, "w", encoding="utf-8") as f:
        f.write("\n".join(header_lines) + "\n")
        
        idx = 1
        for sec in sorted_sections:
            sec_title = sec
            if sec != "## 1. Core":
                idx += 1
                sec_title = f"## {idx}. {sec[3:]}"
                
            f.write(f"\n{sec_title}\n\n")
            for item in sorted(new_sections[sec], key=lambda x: x["file"]):
                f.write(f"### `{item['file']}`\n")
                f.write(item['content'].strip() + "\n\n")
                
        # Append annexe
        annexe_key = next((k for k in sections if k.startswith("## Annexe")), None)
        if annexe_key:
            f.write(f"---\n\n{annexe_key}\n\n")
            for item in sections[annexe_key]:
                if item["file"]:
                    f.write(f"### `{item['file']}`\n")
                f.write(item["content"].strip() + "\n\n")

if __name__ == "__main__":
    main()
