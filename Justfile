package := 'pasted'
default_unittest_suite := 'tests'

install:
    uv sync --group dev

update:
    uv sync --all-groups

upgrade:
    uv sync --all-groups --upgrade

lint:
    uv run ruff check .

typecheck:
    uv run ty check src/ tests/

test: lint typecheck unittest

unittest test_suite=default_unittest_suite:
    uv run pytest -sxv {{test_suite}}

#[doc("write eggs for testing")]
write_eggs:
    #!/bin/bash
    for app in tests/dummy_packages/*; do
        pushd . > /dev/null
        cd $app && python setup.py egg_info
        popd > /dev/null
    done

lf:
    uv run pytest -sxvvv --lf

cov test_suite=default_unittest_suite:
    rm -f .coverage
    rm -rf htmlcov
    uv run pytest --cov-report=html --cov={{package}} {{test_suite}}
    xdg-open htmlcov/index.html


fmt:
    uv run ruff check --fix .
    uv run ruff format src tests
    uv run ty check --fix src tests

release major_minor_patch: test && changelog
    uv version --bump {{major_minor_patch}}

changelog:
    PYTHONPATH=tests/dummy_packages/app1 PLASTER_URI=file+yaml://test.yaml uv run python scripts/write_changelog.py
    cat CHANGELOG.md >> CHANGELOG.md.new
    rm CHANGELOG.md
    mv CHANGELOG.md.new CHANGELOG.md
    $EDITOR CHANGELOG.md

publish:
    git commit -am "Release $(uv version --short --color=never)"
    git push
    git tag "v$(uv version --short --color=never)"
    git push origin "v$(uv version --short --color=never)"
