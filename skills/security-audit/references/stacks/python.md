# Python catalog

Read with catalog.md; this file adds what is specific to Python.

## Access control

- A permission check written with `assert`. Python drops every `assert` when run with `-O`. Safe: an `if` that raises or returns an error. Look for `assert` on a user, a role or an owner.

## Injection

- A shell command built as a string: `subprocess.run(f"convert {name}", shell=True)`, `os.system()`, `os.popen()`. Safe: a list of arguments with `shell=False`, the default, such as `subprocess.run(["convert", name])`. When a value can start with `-`, put `"--"` before it so the program doesn't read it as an option. Look for `shell=True`, `os.system` and `os.popen` with anything but a constant.
- SQL built with an f-string, `%` or `.format()`. The difference can be one character: `cursor.execute("... WHERE id = %s" % id)` is injectable, `cursor.execute("... WHERE id = %s", (id,))` is bound. The placeholder depends on the driver (`%s`, `?` or `:name`). The same holds for SQLAlchemy `text()`, and for Django `raw()`, `extra()` and `RawSQL`. Look for a query string with formatting applied before it reaches `execute()`.
- A table, column or sort field from the request. Binding doesn't cover names. Safe: an allowlist, or a quoting helper such as psycopg's `sql.Identifier`. Look for `order_by` or a column name taken from query parameters.
- Unsafe deserializers on bytes from outside: `pickle`, `shelve`, `marshal`, `dill`, `jsonpickle`, and `yaml.load()` with `yaml.Loader` or `yaml.UnsafeLoader`. Each can run code. Safe: `json`, or `yaml.safe_load()`. Look for these calls on uploads, cookies, cache entries, queue messages or files a user can write.
- `os.path.join(base, name)` and `Path(base) / name` with request input. An absolute `name` throws `base` away; `..` climbs out. Safe: resolve the joined path and check `resolved.is_relative_to(base.resolve())`, or use a helper such as Werkzeug's `safe_join`. A `startswith(base)` check on strings passes `/srv/app2` for `/srv/app`. Look for joins with a file name from the request, a form or an archive.
- `tarfile` extraction without the `data` filter. Before Python 3.14 the default keeps absolute paths, `..`, links out of the folder and device files. Safe: `extractall(dest, filter="data")`, available in 3.12 and in security releases of older versions. The filter itself had bypasses fixed in 2025 patch releases, so check the running Python's patch level too, not just that the filter is set. Look for `extractall()` or `extract()` with no `filter`, and `shutil.unpack_archive()` on uploads.
- `zipfile` itself cleans member paths in `extract()` and `extractall()`. The trap is code that reads `info.filename` and opens `os.path.join(dest, info.filename)` itself. Safe: call `extract()`, or resolve each joined path and check `is_relative_to(dest.resolve())` before writing. Look for a loop over `infolist()` or `namelist()` that writes files.
- XML parsers that resolve entities: lxml with `resolve_entities=True` or `load_dtd=True`, and SAX with `feature_external_ges` turned on. Before lxml 5.0, `resolve_entities` was on by default, so a bare `etree.fromstring(data)` or `etree.XMLParser()` resolves external entities there. Safe: `defusedxml`, or lxml with `resolve_entities=False` and `no_network=True`. Look for the parser options where uploaded XML, SVG or sign-in assertions are parsed; when the parser uses defaults, check the pinned lxml version.
- Template autoescape off. A bare `jinja2.Environment()` doesn't escape; Flask turns it on only for HTML and XML template files, so a `.txt` or `.j2` template that builds HTML isn't escaped. Django escapes by default. Safe: `autoescape=select_autoescape()`. Look for `Environment(` without `autoescape`, `Markup(...)`, `|safe`, `mark_safe()` and `{% autoescape off %}` on user text. Prefer Django's `format_html()` to `mark_safe(f"...")`.
- User text rendered as a template, not into one: `render_template_string(text)`, `jinja2.Template(text)`, `Environment().from_string(text)`. In Jinja this runs code. Safe: a fixed template that takes the text as a variable. Look for these calls with anything but a constant.
- `eval()` and `exec()` on input. Safe: `ast.literal_eval()` for literals, or `json`. Look for both on anything that isn't a constant.
- CSV exports with `csv.writer` or pandas `to_csv()`. Both write cells that start with `=`, `+`, `-`, `@`, a tab or a carriage return as they are. Safe: prefix such cells with `'`. Look for user text in an export with no prefix step.

## Sign-in and secrets

- Tokens, reset codes and session ids from `random`. It is predictable. Safe: `secrets.token_urlsafe()` or `secrets.token_hex()`. Look for `random.choice`, `random.randint` or `random.getrandbits` near a token, code or password.
- Secrets compared with `==`. Safe: `hmac.compare_digest()` or `secrets.compare_digest()`. Look for `==` or `!=` on a token, a signature or an API key.

## Data leaks

- Django `DEBUG = True` or Flask debug mode in production. Error pages show tracebacks, local variables and request data, and Flask's debugger runs code behind a PIN. Safe: `DEBUG` read from the environment with a default of false, and Flask started without `debug=True` or `--debug` in production. Look for the setting read from a default of true, or set in a production settings file.
- Outbound requests with `verify=False`. A network attacker reads or changes the traffic, including any token sent. Safe: leave verification on, or point `verify` at the right CA bundle. Look for `verify=False` and for `ssl._create_unverified_context`.

## Business logic

- Outbound requests with no timeout. `requests` and `urllib` wait forever by default, so a URL the attacker controls can hold a worker until all are busy. It matters when the user picks the host. Safe: `timeout=` on every call. Look for `requests.get(url)` with no `timeout`, and for redirects followed by default to a host the first check didn't see.
