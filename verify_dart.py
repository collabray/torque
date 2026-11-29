import os
import re

lib_dir = r'c:\Users\dedll\Desktop\Torque_app\lib'
test_dir = r'c:\Users\dedll\Desktop\Torque_app\test'

dart_files = []
for root, _, files in os.walk(lib_dir):
    for f in files:
        if f.endswith('.dart'):
            dart_files.append(os.path.join(root, f))
for root, _, files in os.walk(test_dir):
    for f in files:
        if f.endswith('.dart'):
            dart_files.append(os.path.join(root, f))

print(f"Checking {len(dart_files)} Dart files...")

errors = 0
for file_path in dart_files:
    rel_path = os.path.relpath(file_path, r'c:\Users\dedll\Desktop\Torque_app')
    with open(file_path, 'r', encoding='utf-8') as f:
        content = f.read()

    # Check balanced brackets, braces, parentheses
    counts = {'(': 0, ')': 0, '{': 0, '}': 0, '[': 0, ']': 0}
    # ignore string literals
    clean_code = re.sub(r"'(?:\\.|[^'\\])*'", "''", content)
    clean_code = re.sub(r'"(?:\\.|[^"\\])*"', '""', clean_code)
    clean_code = re.sub(r'//.*', '', clean_code)
    clean_code = re.sub(r'/\*[\s\S]*?\*/', '', clean_code)

    for char in clean_code:
        if char in counts:
            counts[char] += 1

    file_errors = []
    if counts['('] != counts[')']:
        file_errors.append(f"Mismatched parentheses: ( = {counts['(']}, ) = {counts[')']}")
    if counts['{'] != counts['}']:
        file_errors.append(f"Mismatched braces: open={counts['{']}, close={counts['}']}")
    if counts['['] != counts[']']:
        file_errors.append(f"Mismatched brackets: [ = {counts['[']}, ] = {counts[']']}")

    # Check relative imports
    imports = re.findall(r"import\s+['\"](.*?)['\"];", content)
    for imp in imports:
        if imp.startswith('package:torque/'):
            subpath = imp.replace('package:torque/', '')
            target = os.path.join(lib_dir, subpath.replace('/', os.sep))
            if not os.path.exists(target):
                file_errors.append(f"Missing package import: {imp} -> {target}")
        elif not imp.startswith('package:') and not imp.startswith('dart:'):
            # relative import
            dir_name = os.path.dirname(file_path)
            target = os.path.normpath(os.path.join(dir_name, imp.replace('/', os.sep)))
            if not os.path.exists(target):
                file_errors.append(f"Missing relative import: {imp} -> {target}")

    if file_errors:
        errors += 1
        print(f"FAILED: {rel_path}")
        for err in file_errors:
            print(f"  - {err}")
    else:
        print(f"OK: {rel_path} ({len(content.splitlines())} lines)")

if errors == 0:
    print("\nALL DART FILES PASSED SYNTAX & IMPORT INTEGRITY CHECKS!")
else:
    print(f"\n{errors} FILES HAVE ERRORS!")
