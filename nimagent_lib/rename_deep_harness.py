import os
import re

directories = ['src', 'tests', 'exemples', 'docs']
extensions = ['.nim', '.md', '.json', '.sh']

replacements = [
    # Paths and imports
    (r'deep_harness_contextual', r'contextual_safety_runtime'),
    (r'deep_harness', r'contextual_safety_runtime'),
    
    # Types and Prefixes
    (r'DeepHarness', r'ContextualSafety'),
    (r'dhm([A-Z])', r'csm\1'), # e.g. dhmPrepareOnly -> csmPrepareOnly
]

for directory in directories:
    for root, _, files in os.walk(directory):
        for file in files:
            if any(file.endswith(ext) for ext in extensions):
                filepath = os.path.join(root, file)
                try:
                    with open(filepath, 'r', encoding='utf-8') as f:
                        content = f.read()
                        
                    new_content = content
                    for old, new in replacements:
                        new_content = re.sub(old, new, new_content)
                        
                    if new_content != content:
                        with open(filepath, 'w', encoding='utf-8') as f:
                            f.write(new_content)
                        print(f"Updated {filepath}")
                except Exception as e:
                    print(f"Error processing {filepath}: {e}")

print("Done string replacements.")
