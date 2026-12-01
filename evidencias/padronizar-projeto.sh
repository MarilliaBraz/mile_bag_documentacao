#!/usr/bin/env bash
# =============================================================================
#  padronizar-projeto.sh
#  Aplica normas de configuração e boas práticas num projeto
#  Java/Spring Boot (Maven) + Angular.
#
#  Baseado na aula "Normas de Configuração de Software e Boas Práticas"
#  (SENAI – Manutenção e Configuração de Software):
#    1. Padronização       -> .editorconfig, Checkstyle, Prettier, .gitattributes
#    2. Código autoexplicativo -> CONVENTIONS.md com regras de nomenclatura
#    3. Comentários        -> regras de quando comentar (o "porquê", não o "o quê")
#    4. Modularização      -> estrutura de pacotes por módulo/feature
#    5. Organização        -> .gitignore, hooks de commit, auditoria do código
#
#  Uso:
#    ./padronizar-projeto.sh [caminho-do-projeto] [opções]
#
#  Opções:
#    --dry-run    Mostra o que seria feito, sem gravar nada
#    --force      Sobrescreve arquivos existentes (cria backup .bak antes)
#    --install    Instala Prettier no frontend via npm
#    --audit      Só roda a auditoria (não cria arquivos)
#    -h, --help   Mostra esta ajuda
# =============================================================================

set -euo pipefail

# ----------------------------------------------------------------------------
# Configuração
# ----------------------------------------------------------------------------
PROJECT_DIR="."
DRY_RUN=false
FORCE=false
INSTALL=false
AUDIT_ONLY=false

MAX_FILE_LINES=300   # acima disso o arquivo provavelmente faz coisa demais

# Cores (desligadas se a saída não for um terminal)
if [[ -t 1 ]]; then
  C_OK=$'\e[32m'; C_WARN=$'\e[33m'; C_INFO=$'\e[36m'; C_ERR=$'\e[31m'; C_RESET=$'\e[0m'
else
  C_OK=""; C_WARN=""; C_INFO=""; C_ERR=""; C_RESET=""
fi

log_ok()    { echo "${C_OK}✔${C_RESET} $*"; }
log_warn()  { echo "${C_WARN}⚠${C_RESET} $*"; }
log_info()  { echo "${C_INFO}→${C_RESET} $*"; }
log_error() { echo "${C_ERR}✖${C_RESET} $*" >&2; }
section()   { echo; echo "${C_INFO}== $* ==${C_RESET}"; }

show_help() { sed -n '2,26p' "$0" | sed 's/^#  \{0,1\}//'; exit 0; }

# ----------------------------------------------------------------------------
# Argumentos
# ----------------------------------------------------------------------------
for arg in "$@"; do
  case "$arg" in
    --dry-run) DRY_RUN=true ;;
    --force)   FORCE=true ;;
    --install) INSTALL=true ;;
    --audit)   AUDIT_ONLY=true ;;
    -h|--help) show_help ;;
    -*)        log_error "Opção desconhecida: $arg"; exit 1 ;;
    *)         PROJECT_DIR="$arg" ;;
  esac
done

if [[ ! -d "$PROJECT_DIR" ]]; then
  log_error "Diretório não encontrado: $PROJECT_DIR"
  exit 1
fi
cd "$PROJECT_DIR"
PROJECT_DIR="$(pwd)"

# ----------------------------------------------------------------------------
# Detecção da estrutura do projeto
# ----------------------------------------------------------------------------
find_first() {
  # Procura um arquivo até 3 níveis, ignorando node_modules e target
  find . -maxdepth 3 -name "$1" -not -path '*/node_modules/*' -not -path '*/target/*' \
    | head -n 1 | xargs -r dirname
}

BACKEND_DIR="$(find_first pom.xml || true)"
FRONTEND_DIR="$(find_first angular.json || true)"

# ----------------------------------------------------------------------------
# Escrita segura: nunca sobrescreve sem --force, e faz backup quando sobrescreve
# ----------------------------------------------------------------------------
write_file() {
  local target="$1"
  local content
  content="$(cat)"

  if [[ -e "$target" && "$FORCE" == false ]]; then
    log_warn "Já existe, mantido: $target  (use --force para substituir)"
    return
  fi

  if $DRY_RUN; then
    log_info "[dry-run] criaria: $target"
    return
  fi

  mkdir -p "$(dirname "$target")"
  if [[ -e "$target" ]]; then
    cp "$target" "$target.bak"
    log_warn "Backup salvo em $target.bak"
  fi
  printf '%s\n' "$content" > "$target"
  log_ok "Criado: $target"
}

# Acrescenta linhas a um arquivo apenas se ainda não existirem
append_unique() {
  local target="$1"; shift
  for line in "$@"; do
    if [[ -f "$target" ]] && grep -qxF "$line" "$target"; then
      continue
    fi
    if $DRY_RUN; then
      log_info "[dry-run] adicionaria '$line' em $target"
    else
      echo "$line" >> "$target"
    fi
  done
}

# =============================================================================
# 1. PADRONIZAÇÃO — formatação igual para todo mundo
# =============================================================================
setup_editorconfig() {
  section "Padronização: .editorconfig"
  write_file ".editorconfig" <<'EOF'
# Regras de formatação compartilhadas por todas as IDEs (IntelliJ, VS Code, Eclipse)
root = true

[*]
charset = utf-8
end_of_line = lf
insert_final_newline = true
trim_trailing_whitespace = true
indent_style = space
indent_size = 2

[*.java]
indent_size = 4
max_line_length = 120

[*.{xml,sql}]
indent_size = 4

[*.md]
trim_trailing_whitespace = false

[Makefile]
indent_style = tab
EOF
}

setup_gitattributes() {
  section "Padronização: .gitattributes"
  write_file ".gitattributes" <<'EOF'
# Normaliza quebras de linha (evita diffs falsos entre Windows e Linux)
* text=auto eol=lf

*.sh   text eol=lf
*.bat  text eol=crlf
*.cmd  text eol=crlf

*.png  binary
*.jpg  binary
*.jar  binary
*.pdf  binary
EOF
}

setup_gitignore() {
  section "Organização: .gitignore"
  append_unique ".gitignore" \
    "# --- Java / Maven ---" "target/" "*.class" "*.log" \
    "# --- Angular / Node ---" "node_modules/" "dist/" ".angular/" \
    "# --- IDEs ---" ".idea/" ".vscode/*" "!.vscode/extensions.json" "*.iml" \
    "# --- Sistema ---" ".DS_Store" "Thumbs.db" \
    "# --- Segredos ---" ".env" ".env.*" "!.env.example" "*.bak"
  $DRY_RUN || log_ok ".gitignore atualizado"
}

setup_checkstyle() {
  [[ -z "$BACKEND_DIR" ]] && return
  section "Padronização: Checkstyle (backend em $BACKEND_DIR)"

  write_file "$BACKEND_DIR/config/checkstyle/checkstyle.xml" <<'EOF'
<?xml version="1.0"?>
<!DOCTYPE module PUBLIC
  "-//Checkstyle//DTD Checkstyle Configuration 1.3//EN"
  "https://checkstyle.org/dtds/configuration_1_3.dtd">

<!-- Regras mínimas: nomenclatura clara, tamanho e duplicação sob controle -->
<module name="Checker">
  <property name="charset" value="UTF-8"/>
  <property name="severity" value="warning"/>

  <module name="FileLength"><property name="max" value="400"/></module>
  <module name="LineLength"><property name="max" value="120"/></module>
  <module name="NewlineAtEndOfFile"/>

  <module name="TreeWalker">
    <!-- Nomenclatura (código autoexplicativo) -->
    <module name="TypeName"/>                       <!-- PascalCase: AlunoService -->
    <module name="MethodName"/>                     <!-- camelCase: calcularMedia -->
    <module name="LocalVariableName">
      <!-- proíbe nomes de 1 letra, exceto em laços (i, j, k) -->
      <property name="format" value="^[a-z][a-zA-Z0-9]+$"/>
      <property name="allowOneCharVarInForLoop" value="true"/>
    </module>
    <module name="MemberName"/>
    <module name="ParameterName"/>
    <module name="ConstantName"/>                   <!-- UPPER_SNAKE: TAXA_MAXIMA -->
    <module name="PackageName">
      <property name="format" value="^[a-z]+(\.[a-z][a-z0-9]*)*$"/>
    </module>

    <!-- Simplicidade (métodos curtos, poucas responsabilidades) -->
    <module name="MethodLength"><property name="max" value="40"/></module>
    <module name="ParameterNumber"><property name="max" value="5"/></module>
    <module name="CyclomaticComplexity"><property name="max" value="10"/></module>
    <module name="NestedIfDepth"><property name="max" value="2"/></module>

    <!-- Organização -->
    <module name="AvoidStarImport"/>
    <module name="UnusedImports"/>
    <module name="OneStatementPerLine"/>
    <module name="MagicNumber">
      <property name="ignoreNumbers" value="-1, 0, 1, 2, 100"/>
    </module>

    <!-- Comentários: TODO precisa de responsável/ticket -->
    <module name="TodoComment">
      <property name="format" value="TODO(?!\(\w+\))"/>
      <message key="todo.match" value="Use TODO(responsável): descrição"/>
    </module>
  </module>
</module>
EOF

  # Trecho para colar no pom.xml (não editamos o pom automaticamente)
  write_file "$BACKEND_DIR/config/checkstyle/pom-snippet.xml" <<'EOF'
<!-- Cole dentro de <build><plugins> no pom.xml -->
<plugin>
  <groupId>org.apache.maven.plugins</groupId>
  <artifactId>maven-checkstyle-plugin</artifactId>
  <version>3.6.0</version>
  <configuration>
    <configLocation>config/checkstyle/checkstyle.xml</configLocation>
    <consoleOutput>true</consoleOutput>
    <failOnViolation>false</failOnViolation>
  </configuration>
  <executions>
    <execution>
      <phase>validate</phase>
      <goals><goal>check</goal></goals>
    </execution>
  </executions>
</plugin>
EOF
  log_info "Cole config/checkstyle/pom-snippet.xml no pom.xml e rode: mvn checkstyle:check"
}

setup_prettier() {
  [[ -z "$FRONTEND_DIR" ]] && return
  section "Padronização: Prettier (frontend em $FRONTEND_DIR)"

  write_file "$FRONTEND_DIR/.prettierrc.json" <<'EOF'
{
  "printWidth": 120,
  "singleQuote": true,
  "trailingComma": "all",
  "semi": true,
  "bracketSpacing": true,
  "arrowParens": "always",
  "endOfLine": "lf",
  "overrides": [
    { "files": "*.html", "options": { "parser": "angular" } }
  ]
}
EOF

  write_file "$FRONTEND_DIR/.prettierignore" <<'EOF'
dist/
node_modules/
.angular/
coverage/
EOF

  if $INSTALL && ! $DRY_RUN; then
    if command -v npm >/dev/null; then
      (cd "$FRONTEND_DIR" && npm install --save-dev --save-exact prettier)
      log_ok "Prettier instalado"
    else
      log_warn "npm não encontrado — instale o Prettier manualmente"
    fi
  else
    log_info "Para instalar: cd $FRONTEND_DIR && npm i -D prettier && ng add @angular-eslint/schematics"
  fi
}

# =============================================================================
# 2 e 3. CÓDIGO AUTOEXPLICATIVO + COMENTÁRIOS — documento de convenções
# =============================================================================
setup_conventions_doc() {
  section "Documentação: CONVENTIONS.md"
  write_file "CONVENTIONS.md" <<'EOF'
# Convenções do Projeto

Regras que todos seguem. Objetivo: qualquer pessoa entende o código sem precisar
perguntar a quem escreveu.

## 1. Nomenclatura (código autoexplicativo)

| Elemento            | Padrão           | Bom                     | Evitar            |
|---------------------|------------------|-------------------------|-------------------|
| Classe / Interface  | PascalCase       | `CadastroAlunoService`  | `Servico1`        |
| Método              | camelCase, verbo | `calcularMediaFinal()`  | `calc()`, `faz()` |
| Variável            | camelCase        | `quantidadeAlunos`      | `qtd`, `x`, `aux` |
| Constante           | UPPER_SNAKE      | `NOTA_MINIMA_APROVACAO` | `n`, `7.0` solto  |
| Booleano            | `is`/`has`/`pode`| `isAtivo`, `hasPermissao` | `flag`, `status`|
| Pacote              | minúsculo        | `br.com.app.aluno`      | `br.com.App.Util` |
| Componente Angular  | kebab-case       | `aluno-form.component.ts` | `AlunoForm.ts`  |

- Nome comprido e claro > nome curto e ambíguo.
- Se precisa de comentário para explicar o nome, troque o nome.
- Números "mágicos" viram constantes com nome.

## 2. Comentários

Comentário **complementa** o código, não substitui nome claro.

Use para:
- explicar algoritmo complexo ou regra de negócio não óbvia;
- registrar **por que** uma decisão foi tomada;
- marcar melhorias futuras: `// TODO(nome): descrição` (sempre com responsável).

Não use para:
- repetir o que o código já diz (`i++; // incrementa i`);
- guardar código morto comentado (o Git já guarda o histórico).

```java
// Ruim: comentário compensa nome ruim
double m = s / q; // média das notas

// Bom: o nome explica, comentário só se houver regra
double mediaNotas = somaNotas / quantidadeAlunos;

// Bom: comentário explica o PORQUÊ
// Arredonda para cima: regulamento exige 1 casa decimal em favor do aluno
double mediaFinal = Math.ceil(mediaNotas * 10) / 10;
```

Classes e métodos públicos de serviço recebem Javadoc/TSDoc curto.

## 3. Modularização

Organize **por funcionalidade (módulo)**, não por tipo técnico.

```
backend/src/main/java/br/com/app/
├── aluno/            ← módulo de cadastro
│   ├── AlunoController.java
│   ├── AlunoService.java
│   ├── AlunoRepository.java
│   ├── Aluno.java
│   └── dto/
├── consulta/         ← módulo de consulta
├── relatorio/        ← módulo de relatório
└── shared/           ← código comum (exceções, utilitários, config)

frontend/src/app/
├── features/
│   ├── aluno/
│   ├── consulta/
│   └── relatorio/
├── shared/           ← componentes/pipes reutilizáveis
└── core/             ← serviços singleton, interceptors, guards
```

- Cada módulo tem **uma responsabilidade**.
- Módulos conversam por interfaces/serviços públicos, não acessando internals.
- Código repetido em 2+ módulos vai para `shared/` (evitar duplicação).

## 4. Tamanho e simplicidade

| Limite                          | Valor |
|---------------------------------|-------|
| Linhas por arquivo              | 300   |
| Linhas por método               | 40    |
| Parâmetros por método           | 5     |
| Níveis de `if` aninhados        | 2     |
| Largura de linha                | 120   |

Passou do limite? Divida em métodos/classes menores.

## 5. Formatação

Automática — não discuta, rode a ferramenta:
- Java: Checkstyle (`mvn checkstyle:check`)
- Angular: Prettier (`npx prettier --write .`) + ESLint (`ng lint`)
- `.editorconfig` garante indentação e encoding iguais em qualquer IDE.

## 6. Commits

Padrão *Conventional Commits*:

```
tipo(escopo): descrição curta no imperativo

feat(aluno): adiciona validação de CPF
fix(relatorio): corrige média com aluno sem nota
refactor(shared): extrai formatação de datas
docs: atualiza CONVENTIONS.md
```

Tipos: `feat`, `fix`, `refactor`, `docs`, `test`, `chore`, `style`, `perf`, `build`, `ci`.
EOF
}

# =============================================================================
# 5. ORGANIZAÇÃO — hooks do Git que aplicam as regras automaticamente
# =============================================================================
setup_git_hooks() {
  section "Organização: hooks do Git"

  write_file ".githooks/commit-msg" <<'EOF'
#!/usr/bin/env bash
# Exige mensagens no padrão Conventional Commits
msg_file="$1"
pattern='^(feat|fix|refactor|docs|test|chore|style|perf|build|ci|revert)(\([a-z0-9-]+\))?!?: .{3,}'

if ! head -n 1 "$msg_file" | grep -Eq "$pattern"; then
  echo "✖ Mensagem de commit fora do padrão."
  echo "  Use: tipo(escopo): descrição"
  echo "  Ex.: feat(aluno): adiciona validação de CPF"
  exit 1
fi
EOF

  write_file ".githooks/pre-commit" <<'EOF'
#!/usr/bin/env bash
# Verificações rápidas antes de cada commit
staged=$(git diff --cached --name-only --diff-filter=ACM)
[ -z "$staged" ] && exit 0
fail=0

# Proíbe prints de debug esquecidos
if echo "$staged" | grep -E '\.java$' | xargs -r grep -nE 'System\.(out|err)\.print' ; then
  echo "✖ Remova System.out/err (use um Logger)."; fail=1
fi
if echo "$staged" | grep -E '\.ts$' | grep -v '\.spec\.ts$' | xargs -r grep -nE 'console\.log\(' ; then
  echo "✖ Remova console.log."; fail=1
fi

# Proíbe segredos óbvios
if echo "$staged" | xargs -r grep -nEi '(password|senha|secret|api[_-]?key)\s*[:=]\s*["'\''][^"'\''$]{4,}' ; then
  echo "✖ Possível segredo no código. Use variável de ambiente."; fail=1
fi

# Formata arquivos do frontend, se o Prettier estiver instalado
if command -v npx >/dev/null && echo "$staged" | grep -qE '\.(ts|html|scss|json)$'; then
  echo "$staged" | grep -E '\.(ts|html|scss|json)$' \
    | xargs -r npx --no-install prettier --check 2>/dev/null || \
    echo "⚠ Prettier encontrou arquivos fora do padrão (rode: npx prettier --write .)"
fi

exit $fail
EOF

  if ! $DRY_RUN; then
    chmod +x .githooks/commit-msg .githooks/pre-commit 2>/dev/null || true
    if git rev-parse --git-dir >/dev/null 2>&1; then
      git config core.hooksPath .githooks
      log_ok "Hooks ativados (git config core.hooksPath .githooks)"
    else
      log_warn "Não é um repositório Git — rode 'git init' e depois: git config core.hooksPath .githooks"
    fi
  fi
}

setup_vscode() {
  section "Organização: extensões recomendadas (VS Code)"
  write_file ".vscode/extensions.json" <<'EOF'
{
  "recommendations": [
    "editorconfig.editorconfig",
    "esbenp.prettier-vscode",
    "angular.ng-template",
    "dbaeumer.vscode-eslint",
    "vscjava.vscode-java-pack",
    "shengchen.vscode-checkstyle"
  ]
}
EOF
}

# =============================================================================
# AUDITORIA — aponta onde o código atual foge das boas práticas
# =============================================================================
run_audit() {
  section "Auditoria do código"
  local src_files
  src_files=$(find . -type f \( -name '*.java' -o -name '*.ts' \) \
    -not -path '*/node_modules/*' -not -path '*/target/*' \
    -not -path '*/dist/*' -not -path '*/.angular/*' 2>/dev/null || true)

  if [[ -z "$src_files" ]]; then
    log_warn "Nenhum arquivo .java ou .ts encontrado."
    return
  fi

  local total
  total=$(echo "$src_files" | wc -l | tr -d ' ')
  log_info "$total arquivos analisados"

  echo; echo "Arquivos grandes (> $MAX_FILE_LINES linhas) — candidatos a modularizar:"
  local big
  big=$(echo "$src_files" | xargs wc -l 2>/dev/null | grep -v ' total$' \
        | awk -v max="$MAX_FILE_LINES" '$1 > max {printf "  %5d  %s\n", $1, $2}' | sort -rn)
  [[ -n "$big" ]] && echo "$big" || log_ok "nenhum"

  echo; echo "Prints de debug (System.out / console.log):"
  local prints
  prints=$(echo "$src_files" | xargs grep -nHE 'System\.(out|err)\.print|console\.log\(' 2>/dev/null \
           | grep -v '\.spec\.ts:' | head -n 20 || true)
  [[ -n "$prints" ]] && echo "$prints" | sed 's/^/  /' || log_ok "nenhum"

  echo; echo "Nomes de variável pouco descritivos (aux, temp, tmp, data2, obj...):"
  local bad_names
  bad_names=$(echo "$src_files" | xargs grep -nHE \
    '\b(int|long|double|String|var|let|const|boolean)\s+(aux|temp|tmp|obj|dados|data[0-9]|x[0-9]?|y|a|b|c)\s*[=;:]' \
    2>/dev/null | head -n 20 || true)
  [[ -n "$bad_names" ]] && echo "$bad_names" | sed 's/^/  /' || log_ok "nenhum"

  echo; echo "TODO/FIXME sem responsável:"
  local todos
  todos=$(echo "$src_files" | xargs grep -nHE '(TODO|FIXME)([^(]|$)' 2>/dev/null | head -n 20 || true)
  [[ -n "$todos" ]] && echo "$todos" | sed 's/^/  /' || log_ok "nenhum"

  echo; echo "Código comentado (provável código morto):"
  local dead
  dead=$(echo "$src_files" | xargs grep -nHE '^\s*//.*(;|\{|\})\s*$' 2>/dev/null | head -n 15 || true)
  [[ -n "$dead" ]] && echo "$dead" | sed 's/^/  /' || log_ok "nenhum"

  echo; echo "Imports com * (Java):"
  local star
  star=$(echo "$src_files" | grep '\.java$' | xargs -r grep -nHE '^import .*\.\*;' 2>/dev/null | head -n 15 || true)
  [[ -n "$star" ]] && echo "$star" | sed 's/^/  /' || log_ok "nenhum"
}

# =============================================================================
# Execução
# =============================================================================
echo "${C_INFO}Padronizando projeto em:${C_RESET} $PROJECT_DIR"
echo "  Backend (Maven):   ${BACKEND_DIR:-não encontrado}"
echo "  Frontend (Angular): ${FRONTEND_DIR:-não encontrado}"
$DRY_RUN && log_warn "Modo dry-run: nada será gravado"

if ! $AUDIT_ONLY; then
  setup_editorconfig
  setup_gitattributes
  setup_gitignore
  setup_checkstyle
  setup_prettier
  setup_conventions_doc
  setup_git_hooks
  setup_vscode
fi

run_audit

section "Pronto"
echo "Próximos passos:"
echo "  1. Leia e ajuste o CONVENTIONS.md com a equipe"
[[ -n "$BACKEND_DIR" ]]  && echo "  2. Cole $BACKEND_DIR/config/checkstyle/pom-snippet.xml no pom.xml"
[[ -n "$FRONTEND_DIR" ]] && echo "  3. cd $FRONTEND_DIR && npm i -D prettier && npx prettier --write ."
echo "  4. git add . && git commit -m \"chore: padroniza configuração do projeto\""
