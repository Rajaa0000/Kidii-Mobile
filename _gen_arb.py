from pathlib import Path
import re
import json

fr = Path("lib/core/l10n/gen/app_localizations_fr.dart").read_text(encoding="utf-8")
ar = Path("lib/core/l10n/gen/app_localizations_ar.dart").read_text(encoding="utf-8")
base = Path("lib/core/l10n/gen/app_localizations.dart").read_text(encoding="utf-8")

# Simple getters
getter_re = re.compile(
    r"String get (\w+) =>\s*'((?:\\'|[^'])*)';",
    re.M,
)
getter_re2 = re.compile(
    r"String get (\w+) =>\s*'((?:\\'|[^'])*)'\s*;",
    re.M,
)

# Multiline getters: String get x =>\n      'a';
ml_get = re.compile(
    r"String get (\w+) =>\s*\n\s*'((?:\\'|[^'])*)';",
    re.M,
)

# Methods
method_re = re.compile(
    r"String (\w+)\(([^)]+)\) \{\s*return '((?:\\'|[^'])*)';\s*\}",
    re.S,
)

# Placeholders from comments in app_localizations.dart
comment_re = re.compile(
    r"/// \*\*'(.+?)'\*\*\s+String (?:get )?(\w+)",
    re.S,
)

def unescape(s):
    return s.replace(r"\'", "'").replace(r"\\", "\\")

def parse_file(text):
    out = {}
    for m in re.finditer(r"String get (\w+) =>\s*((?:'[^']*'\s*)+);", text):
        key = m.group(1)
        parts = re.findall(r"'([^']*)'", m.group(2))
        out[key] = unescape("".join(parts))
    for m in method_re.finditer(text):
        key = m.group(1)
        params = m.group(2)
        body = unescape(m.group(3))
        names = [p.strip().split()[-1] for p in params.split(",") if p.strip()]
        for n in names:
            body = body.replace(f"${n}", "{" + n + "}")
        out[key] = (body, names, params)
    return out

fr_map = parse_file(fr)
ar_map = parse_file(ar)

# types from dart signatures in app_localizations
sig_re = re.compile(r"  String (\w+)\(([^)]+)\);")
types = {}
for m in sig_re.finditer(base):
    types[m.group(1)] = [p.strip() for p in m.group(2).split(",") if p.strip()]

fr_arb = {"@@locale": "fr"}
ar_arb = {"@@locale": "ar"}

# preserve insertion order from generated FR class
order = []
for m in re.finditer(r"  String get (\w+)|  String (\w+)\(", fr):
    order.append(m.group(1) or m.group(2))

seen = set()
for key in order:
    if key in seen:
        continue
    seen.add(key)
    val = fr_map[key]
    if isinstance(val, tuple):
        text, names, params = val
        fr_arb[key] = text
        placeholders = {}
        dart_params = types.get(key, [])
        for p in dart_params:
            parts = p.split()
            typ, name = parts[0], parts[1]
            dart_type = {"String": "String", "int": "int"}[typ]
            placeholders[name] = {"type": dart_type}
        fr_arb[f"@{key}"] = {"placeholders": placeholders}
        ar_val = ar_map[key]
        ar_arb[key] = ar_val[0] if isinstance(ar_val, tuple) else ar_val
    else:
        fr_arb[key] = val
        ar_arb[key] = ar_map[key] if not isinstance(ar_map[key], tuple) else ar_map[key][0]

Path("lib/core/l10n/app_fr.arb").write_text(
    json.dumps(fr_arb, ensure_ascii=False, indent=2) + "\n", encoding="utf-8"
)
Path("lib/core/l10n/app_ar.arb").write_text(
    json.dumps(ar_arb, ensure_ascii=False, indent=2) + "\n", encoding="utf-8"
)
print("keys", len(order))
