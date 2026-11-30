"""End-to-end tests for the generated parsers. After building both executables, run python3 tests.py."""
import subprocess
from pathlib import Path
from tempfile import TemporaryDirectory

BASE = Path(__file__).resolve().parent

def run(name, code):
    with TemporaryDirectory() as d:
        p = Path(d) / 'input.c'
        p.write_text(code)
        return subprocess.run([str(BASE / name), str(p)], capture_output=True, text=True)

def tree(output):
    return output.splitlines()[2:]

code = 'int main() { int x = 8 - 3 - 2; return x + 2 * 5; }'
expected = '''Program
    |-- Function: main
        |-- Type: int
        |-- Block
            |-- Declaration
                |-- Type: int
                |-- Identifier: x
                |-- -
                    |-- -
                        |-- Number: 8
                        |-- Number: 3
                    |-- Number: 2
            |-- Return
                |-- +
                    |-- Identifier: x
                    |-- *
                        |-- Number: 2
                        |-- Number: 5'''.splitlines()
for exe in ['parse_tree', 'abstract_syntax_tree']:
    for source in [code, (BASE/'sample.c').read_text(), 'int main() {}',
                   'int main() { int x; if (x != 0) { return (x + 1) * 2; } }',
                   'int main() { /* comment */ return 1 / 2; }']:
        r = run(exe, source)
        assert r.returncode == 0, (exe, source, r.stderr)
    for source in [(BASE/'invalid.c').read_text(), 'int main() { return 01; }',
                   'int main() { return 1abc; }', 'int main() { /* missing end',
                   'int main() { return 1 + ; }', 'int main() {} junk']:
        r = run(exe, source)
        assert r.returncode != 0, (exe, source, r.stdout)
    print(exe, 'acceptance/rejection tests passed')
assert tree(run('abstract_syntax_tree', code).stdout) == expected
cst = tree(run('parse_tree', code).stdout)
assert any(line.strip() == '|-- ;' for line in cst)
assert any(line.strip() == '|-- epsilon' for line in cst)
assert any(line.strip() == '|-- Expression' for line in cst)
print('AST exact shape and CST structural tests passed')
