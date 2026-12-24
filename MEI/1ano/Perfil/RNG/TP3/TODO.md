# TP3 RFM: o que falta fazer

Entrega: **19/12/2026** no BlackBoard (relatório no Overleaf do grupo).

## Já feito
- Atividade inicial, 2.1 (A/B), O1, O2 e O3: evidências em `evidencias_vm_imsi202/` (IMSI `imsi-208930000000202`).
- O4 (`specificPath` `1.0.0.1/32` → `8.8.4.4/32`): executado na VM em 11/12, evidências em `evidencias_vm_imsi202/O4/`.
- Relatório no modelo do professor: `Conteudo/RFM_TP3_26_27_GRP2/bare_jrnl.tex` (compila, 8 páginas).

## Obrigatório
- [x] Nomes e números no `\author{...}`: José Novais (PG63992), João Neiva (PG63978), Afonso Quartas (PG63917).
- [ ] **Subir para o Overleaf** `bare_jrnl.tex` e o novo `bibtex/bib/tp3.bib`.
- [ ] **Compilar no Overleaf** e verificar o diagrama (fig. 1) e a tabela O1–O4 (tabela IV).
  - Compilado localmente em 16/12 (TeX Live 2026, `latexmk -pdf`): 8 páginas, sem erros nem avisos; "Análise Crítica" = 17 linhas.
- [ ] **Rever o texto em grupo**, sobretudo a comparação A/B, a análise crítica e a conclusão.
- [x] **Número do João Neiva:** confirmado `PG63978` (o `.tex` estava certo). Placeholder `Autor(es):` do `\markboth` substituído por `Novais, Neiva e Quartas`.
- [x] **Confirmar com o Afonso** que o grupo usa o IMSI `...0202`. Confirmado pelo Afonso (15/12); `bare_jrnl.tex` revisto (incluindo "Repetição independente" do O4) e logs de `evidencias_2_1/`, `evidencias_O3/` e `evidencias_O4/` desbloqueados no `.gitignore`.
- [x] **Não usar `evidencias_atividade_inicial/` (27/11) como evidência de ULCL.** Os logs do AMF e do SMF mostram que o UE registado foi `imsi-208930000000001`, e não o `...0002` que está nos ficheiros de configuração. Como esse IMSI não está em `members`, o SMF não aplicou o `specificPath`: não há `Has pre-config ULCL paths` nem `EstablishULCL` no log. O ping a 1.0.0.1 do ficheiro `05_...` passou pelo PSA-UPF, e não "via I-UPF" como lá diz. (`04_ueransim_supi.txt` foi regerado na VM com o `ls` de `binder/nr-binder` e o `uecfg-ulcl.yaml` correto.)
- [x] O4 do Afonso (`evidencias_O4/`, `9.9.9.9/32`) acrescentado ao relatório como "Repetição independente" no fim do O4; o O4 principal continua a ser o da VM (`8.8.4.4/32`).
- [x] Enviar ao Afonso o `NOTAS_AFONSO.md`, com a revisão das evidências dele. (Revisto e respondido em `NOTAS_AFONSO.md`.)
- [x] Adicionar `tp3.bib` ao git e não incluir no commit os ficheiros gerados pela compilação (`bare_jrnl.pdf`, `.bbl`, `.synctex.gz`).

## Antes do commit/push
- [x] `.DS_Store` tirados do stage e no `.gitignore`.
- [x] **Segredos:** o enunciado pede só parâmetros não secretos.
  - [x] `evidencias_atividade_inicial/uecfg_utilizado.yaml` (do Afonso): `key` e `op` substituídos por `"<omitido>"`.
  - `evidencias_vm_imsi202/capturas/execucao1_br-free5gc.pcap` e `O4_br-free5gc.pcap` contêm a K e o OPc no tráfego SBI entre NFs (HTTP sem TLS). São as chaves de teste por omissão do free5GC. **Decisão (16/12): ficam.** São as chaves públicas de teste do free5GC, já estão no histórico do GitHub e o relatório cita estes pcaps. Os logs do Afonso (`ea1edce`) foram verificados e não têm K/OPc.
- [x] `git pull` feito (rebase do commit local `add` sobre o `a498a84` do Afonso, sem conflitos).
- [x] `.gitignore`: os `*.log` de `evidencias_vm_imsi202/` deixam de ser ignorados, porque o relatório os cita, e os ficheiros gerados pelo LaTeX passam a ser ignorados.
- [x] ~~Tirar os pcaps com K/OPc antes do push~~: já publicados no `d81117c`; decidido mantê-los (ver acima).
- [x] Commit e push de `evidencias_vm_imsi202/` e `Conteudo/` (`d81117c`): o relatório cita caminhos dentro de `evidencias_vm_imsi202/`.

## Opcional
- [x] Apagar `evidencias_tp3/captura_ulcl.pcap`: só tem PFCP Heartbeats e não é evidência de nada.
- [x] Corrigir `evidencias_atividade_inicial/04_ueransim_supi.txt`: regerado de raiz na VM com o output real de `/ueransim/binder/nr-binder` e `config/uecfg-ulcl.yaml`.
- [ ] Acrescentar à `tp3.bib` a versão ou release das normas 3GPP, se o professor exigir.
- [ ] VM: os contentores do free5GC continuam ligados. Para os parar: `cd ~/free5gc-compose && docker compose -f docker-compose-ulcl.yaml down`.
- [x] Pasta `relatorio/` apagada.

## Repetir o O4, se for preciso
Na VM, com o cenário parado (`docker compose ... down`) e o `uerouting.yaml` em `1.0.0.1/32`, que é o estado atual:
```
~/tp3-evidencias/scripts/o4.sh
```
