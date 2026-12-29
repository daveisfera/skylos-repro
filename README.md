# Skylos false-positive reproducers

Small, working programs where [Skylos](https://github.com/duriantaco/skylos) reports live code as unused. Every case happens in **5.13.0**. The last three still happen in **5.14.0**, as do `app` and `helper`, which Skylos expects to be listed as entrypoints in its config. Earlier cases are in the git history.

| Case | Wrongly reported | Extra flags | Issue |
|------|------------------|-------------|-------|
| `1400_nested_function_import/` | import `Loader`, used only by a nested function defined above the import | | [#1400](https://github.com/duriantaco/skylos/issues/1400) |
| `1401_suppressed_caller/` | `is_known` and `helper`, called only by a DRF `@action` method and a `# skylos: ignore` function | | [#1401](https://github.com/duriantaco/skylos/issues/1401) |
| `1402_middleware_process_exception/` | `process_exception` (on ErrorMiddleware), a class listed in `MIDDLEWARE` without `MiddlewareMixin` | | [#1402](https://github.com/duriantaco/skylos/issues/1402) |
| `1403_local_named_like_method/` | `dates` (on Client), called as `dates = client.dates()` | | [#1403](https://github.com/duriantaco/skylos/issues/1403) |
| `1404_nested_serializer_field/` | `history`, a DRF serializer field whose `Meta.fields` extends the parent's | | [#1404](https://github.com/duriantaco/skylos/issues/1404) |
| `1405_same_named_methods_exclude/` | `rows` (on Csv and Xls), when `--exclude` turns off the reachability pass | `--no-grep-verify --exclude legacy` | [#1405](https://github.com/duriantaco/skylos/issues/1405) |
| `1406_underscore_class/` | `replay` and `_handle` (on _Replayer), a class whose name starts with an underscore | `--no-grep-verify --exclude legacy`, generated `data.py` | [#1406](https://github.com/duriantaco/skylos/issues/1406) |
| `1407_factory_step_limit/` | `rows` (on Csv and Xls), called on an object returned by a factory | `--no-grep-verify --exclude legacy`, generated `data.py` | [#1407](https://github.com/duriantaco/skylos/issues/1407) |
| `celery_app/` | `app`, which `celery -A proj` finds by name | | [#1410](https://github.com/duriantaco/skylos/issues/1410) |
| `model_method_caller/` | `total_with_tax`, called only by a model method that runs on `Order.objects.get()` | `--no-grep-verify` | [#1448](https://github.com/duriantaco/skylos/issues/1448) |
| `inherited_same_name/` | `_load` (on PlayerData and TeamData), called as `self._load()` in subclasses | `--no-grep-verify` | [#1449](https://github.com/duriantaco/skylos/issues/1449) |
| `method_returns_class/` | `rows` (on Csv and Xls), when a method picks the class and the returned list is passed on | `--no-grep-verify` | [#1450](https://github.com/duriantaco/skylos/issues/1450) |

Every case also has a `never_called` function that really is unused and must be reported. It shows that the scan worked.

## Run

```bash
./run.sh                              # 5.13.0-python3.11, needs Docker
./run.sh <image tag>                  # another released version
SKYLOS=/path/to/bin/skylos ./run.sh   # a local install, such as a PR checkout
```

Each case is copied to a temporary folder and scanned there with `skylos . -c 80` plus its extra flags. Don't scan the repo root: the cases reuse file and class names, which changes the results.

For each symbol the script prints:

- `FALSE POSITIVE`: still wrongly reported.
- `NOT REPORTED`: no longer reported, so the case can probably be removed.
- `INVALID`: `never_called` wasn't reported, so the scan can't be trusted.

The script generates a 60 KB `data.py` for #1406 and #1407. Its 30,000 list items push the project past a 50,000-step limit in Skylos, which otherwise keeps these methods. #1406 describes a 1,100,000-item file without `--exclude`; the smaller file plus `--exclude legacy` shows the same bug faster.

## Adding a case

- The program must run and really use the reported symbol. Use the real Django, DRF or Celery, not stand-ins.
- Include a `never_called` function and add the case to `run.sh`.
- Remove the case once a release fixes it.
