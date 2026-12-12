import os
import subprocess
import sys
import tempfile
import unittest
from pathlib import Path

SHFMT = sys.argv.pop(1)


class ShfmtTest(unittest.TestCase):
    def setUp(self) -> None:
        self.directory = tempfile.TemporaryDirectory()
        self.addCleanup(self.directory.cleanup)
        self.root = Path(self.directory.name)
        self.env = dict(
            os.environ, HOME=str(self.root / "home"), XDG_CONFIG_HOME=str(self.root / "config")
        )
        if sys.platform == "darwin":
            config_root = Path(self.env["HOME"]) / "Library/Application Support"
        else:
            config_root = Path(self.env["XDG_CONFIG_HOME"])
        self.fallback = config_root / "shfmt/editorconfig"

    def format(self, source: str, filename: str = "script.sh", *args: str) -> str:
        result = subprocess.run(
            [SHFMT, "--filename", str(self.root / filename), *args],
            input=source,
            text=True,
            capture_output=True,
            env=self.env,
            check=True,
        )
        return result.stdout

    def test_defaults(self) -> None:
        self.assertEqual(
            self.format("if true; then\necho x >out\nfi\n"), "if true; then\n    echo x > out\nfi\n"
        )

    def test_project_overrides_defaults(self) -> None:
        (self.root / ".editorconfig").write_text(
            "root = true\n[*]\nindent_style = space\nindent_size = 2\nspace_redirects = false\n"
        )
        self.assertEqual(
            self.format("if true; then\necho x >out\nfi\n"), "if true; then\n  echo x >out\nfi\n"
        )

    def test_nested_and_extensionless(self) -> None:
        (self.root / ".editorconfig").write_text(
            "root = true\n[*]\nindent_style = space\nindent_size = 2\n"
        )
        child = self.root / "child"
        child.mkdir()
        (child / ".editorconfig").write_text("[*]\nindent_size = 3\n")
        self.assertEqual(
            self.format("#!/bin/bash\nif true; then\necho x\nfi\n", "child/script"),
            "#!/bin/bash\nif true; then\n   echo x\nfi\n",
        )

    def test_default_properties_fill_project_gaps(self) -> None:
        (self.root / ".editorconfig").write_text(
            "root = true\n[*]\nindent_style = space\nindent_size = 2\n"
        )
        self.assertIn("  echo x > out", self.format("if true; then\necho x >out\nfi\n"))

    def test_user_fallback_is_not_overwritten(self) -> None:
        self.fallback.parent.mkdir(parents=True)
        supplied = "[*]\nindent_style = space\nindent_size = 7\n"
        self.fallback.write_text(supplied)
        self.assertIn("\n       echo x\n", self.format("if true; then\necho x\nfi\n"))
        self.assertEqual(self.fallback.read_text(), supplied)
        (self.root / ".editorconfig").write_text("root = true\n[*]\nindent_size = 2\n")
        self.assertIn("\n  echo x\n", self.format("if true; then\necho x\nfi\n"))

    def test_user_fallback_symlink_is_not_overwritten(self) -> None:
        supplied = self.root / "supplied-editorconfig"
        supplied.write_text("[*]\nindent_style = space\nindent_size = 5\n")
        self.fallback.parent.mkdir(parents=True)
        self.fallback.symlink_to(supplied)
        self.assertIn("\n     echo x\n", self.format("if true; then\necho x\nfi\n"))
        self.assertEqual(self.fallback.readlink(), supplied)

    def test_invalid_fallback_fails(self) -> None:
        self.fallback.parent.mkdir(parents=True)
        self.fallback.write_text("[directory/*.sh]\nindent_size = 2\n")
        with self.assertRaises(subprocess.CalledProcessError):
            self.format("echo x\n")

    def test_explicit_flags(self) -> None:
        self.assertEqual(
            self.format("if true; then\necho x\nfi\n", "script.sh", "-i", "6"),
            "if true; then\n      echo x\nfi\n",
        )

    def test_ignore_explicit_file(self) -> None:
        (self.root / ".editorconfig").write_text("root = true\n[script.sh]\nignore = true\n")
        self.assertEqual(self.format("not valid ( shell\n"), "")

    def test_quoted_associative_keys_preserve_bash_behavior(self) -> None:
        source = """#!/bin/bash
declare -gA values=(
  ["foo-bar"]=one
  ["foo - bar"]=two
  ["quoted-key"]=three
  ["a+b"]=four
)
printf '%s\\n' "${values["foo-bar"]}" "${values["foo - bar"]}"
printf '%s\\n' "${values["quoted-key"]}" "${values["a+b"]}"
"""
        formatted = self.format(source)
        before = subprocess.run(
            ["bash", "-eu", "-c", source], capture_output=True, text=True, check=True
        )
        after = subprocess.run(
            ["bash", "-eu", "-c", formatted], capture_output=True, text=True, check=True
        )
        self.assertEqual(before.stdout, "one\ntwo\nthree\nfour\n")
        self.assertEqual(after.stdout, before.stdout)
        self.assertEqual(self.format(formatted), formatted)

    def test_write_preserves_keys(self) -> None:
        path = self.root / "script.sh"
        path.write_text('#!/bin/bash\ndeclare -A values=(["foo-bar"]=one)\n')
        subprocess.run([SHFMT, "-w", str(path)], check=True, env=self.env)
        self.assertIn('["foo-bar"]=one', path.read_text())


if __name__ == "__main__":
    unittest.main()
