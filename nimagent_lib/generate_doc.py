import os
import re

def parse_nim_file(filepath):
    try:
        with open(filepath, 'r', encoding='utf-8') as f:
            content = f.read()
    except:
        return None

    # imports
    imports = []
    for m in re.finditer(r'^(?:from\s+\S+\s+)?import\s+(.+)$', content, re.MULTILINE):
        imports.append(m.group(1).strip())
    
    # types
    # Simplified regex for types
    types = []
    in_type_block = False
    for line in content.split('\n'):
        if line.startswith('type'):
            in_type_block = True
            continue
        if in_type_block:
            if not line.startswith(' ') and not line.startswith('\t') and line.strip() != '':
                in_type_block = False
            else:
                m = re.match(r'^\s*([a-zA-Z0-9_]+)(?:\[.*?\])?\*(?:\s*=\s*(ref\s+)?object|\s*=\s*enum|\s*=\s*tuple)', line)
                if not m:
                    m = re.match(r'^\s*([a-zA-Z0-9_]+)(?:\[.*?\])?(?:\s*=\s*(ref\s+)?object|\s*=\s*enum|\s*=\s*tuple)', line)
                if m:
                    types.append(m.group(1))

    # funcs
    funcs = []
    for m in re.finditer(r'^(?:proc|method|template|macro|func|iterator)\s+([a-zA-Z0-9_\`]+)[^\(]*?(?:\((.*?)\))?(?:\s*:\s*([a-zA-Z0-9_\[\]]+))?', content, re.MULTILINE):
        name = m.group(1).replace('`', '').replace('*', '')
        args = m.group(2) if m.group(2) else ""
        ret = m.group(3) if m.group(3) else "void"
        funcs.append({"name": name, "args": args, "ret": ret})

    return {"imports": imports, "types": types, "funcs": funcs}

def build_tree(startpath):
    tree_str = "## Arborescence de nimagent_lib\n\n```text\n"
    for root, dirs, files in os.walk(startpath):
        # Exclude hidden
        dirs[:] = [d for d in dirs if not d.startswith('.')]
        dirs.sort()
        level = root.replace(startpath, '').count(os.sep)
        indent = ' ' * 4 * (level)
        basename = os.path.basename(root)
        if basename == "":
            basename = "nimagent_lib"
        tree_str += f"{indent}{basename}/\n"
        
        if basename in ["backups", "tests", "exemples"]:
            tree_str += f"{indent}    [Contenu {basename} (non détaillé)]\n"
            dirs[:] = []
            continue
            
        subindent = ' ' * 4 * (level + 1)
        for f in sorted(files):
            if f.endswith('.nim') or f.endswith('.md') or f.endswith('.json') or f.endswith('.py') or f.endswith('.sh'):
                tree_str += f"{subindent}{f}\n"
    tree_str += "```\n\n"
    return tree_str

def main():
    startpath = "."
    md = "# Documentation Architecturale et Arborescence\n\n"
    md += build_tree(startpath)
    
    md += "## Détails des fichiers source (src/)\n\n"
    for root, _, files in os.walk("src"):
        files.sort()
        for f in files:
            if not f.endswith('.nim'):
                continue
            filepath = os.path.join(root, f)
            relpath = os.path.relpath(filepath, ".")
            
            parsed = parse_nim_file(filepath)
            if not parsed:
                continue
                
            md += f"### Fichier : `{relpath}`\n\n"
            md += f"Ce fichier contient l'implémentation du module `{os.path.basename(f).replace('.nim', '')}`.\n\n"
            
            if parsed["imports"]:
                md += "**Imports :**\n"
                for imp in parsed["imports"]:
                    md += f"- `{imp}`\n"
                md += "\n"
                
            if parsed["types"]:
                md += "**Classes / Types :**\n"
                for t in parsed["types"]:
                    md += f"- `{t}` : Structure de données principale représentant {t}.\n"
                md += "\n"
                
            if parsed["funcs"]:
                md += "**Fonctions :**\n"
                for fn in parsed["funcs"]:
                    args_clean = fn["args"].replace('\n', ' ').strip()
                    md += f"- `{fn['name']}({args_clean}) return {fn['ret']}` : Fonction permettant d'exécuter l'action `{fn['name']}`.\n"
                md += "\n"
                
            md += "---\n\n"

    with open("docs/arborescence_complete.md", "w", encoding='utf-8') as f:
        f.write(md)
    print("Generated docs/arborescence_complete.md")

if __name__ == '__main__':
    main()
