import subprocess
import yaml

text = subprocess.check_output(["git", "show", "a03fc78:pubspec.lock"], text=True)
data = yaml.safe_load(text)
for name, meta in data["packages"].items():
    dep = meta.get("dependency")
    if dep and dep != "transitive":
        print(f"{name}: {meta.get('version')} ({dep})")
