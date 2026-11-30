# 조립/install — 조각을 받아 정해진 모양의 글을 만든다 — 줄 · 표 · 메시지

> 생성물 — 원본은 각 함수 위 주석(역할 · 종류 · 예). 2개.

### scv_first_run_line
- 역할: 수화되지 않은 프로젝트의 진단에 실을 한 줄을 만든다 — 첫 설치 명령을 가리킨다. 수화됐거나 알 수 없으면 빈 값
- 위치: scripts/lib/install.sh · @pure · sh
- 예: `0 → "  This directory is not hydrated yet — run action:install once (workflow files, settings, language, tool check)."`
- 예: `no "x:install" → "  This directory is not hydrated yet — run x:install once (workflow files, settings, language, tool check)."`
- 예: `1 → ""`
- 예: `yes → ""`
- 예: `"" → ""`

### scv_install_report
- 역할: 단계별 결과 줄들(단계 · 결과 · 덧붙일 말을 탭으로 나눔)을 끝 보고 글로 만든다 — 첫 줄이 전체 판정(done · already · incomplete · failed)
- 위치: scripts/lib/install.sh · @pure · sh
- 예: `$'hydrate\talready\nsettings\talready\nlang\talready\tkorean\ntools\tok' → $'INSTALL: already — everything was already set up, nothing changed\n  hydrate   already\n  settings  already\n  lang      already   korean\n  tools     ok'`
- 예: `$'hydrate\tdone\nsettings\tdone\nlang\tdone\tkorean\ntools\tmissing\tgh ffmpeg' → $'INSTALL: done — first-time setup finished\n  hydrate   done      SCV workflow files added under scv/ (files already there were kept)\n  settings  done      scv/scv_settings.json created with every key at its default\n  lang      done      korean\n  tools     missing   gh ffmpeg — action:install-deps shows the install commands'`
- 예: `$'hydrate\tdone\nsettings\talready\nlang\tneed\ntools\tok' → $'INSTALL: incomplete — the language is not set yet\n  hydrate   done      SCV workflow files added under scv/ (files already there were kept)\n  settings  already\n  lang      need      not set — ask the user once, then run again with --lang LANGUAGE\n  tools     ok'`
- 예: `$'hydrate\tfailed\tno write access\nsettings\talready\nlang\tkept\tenglish\ntools\tok' → $'INSTALL: failed — a step could not finish\n  hydrate   failed    no write access\n  settings  already\n  lang      kept      english — already set, not changed (change it with scripts/settings-set.sh SCV_LANG=LANGUAGE)\n  tools     ok'`
- 예: `"" → "INSTALL: already — everything was already set up, nothing changed"`
