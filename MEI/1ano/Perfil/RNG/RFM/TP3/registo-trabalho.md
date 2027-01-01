# Registo do trabalho — TP3 RFM (Redes Móveis 5G SA / ULCL) — Grupo 2

Este registo junta, por ordem, tudo o que foi feito no ambiente, com os comandos, os resultados e onde ficaram as evidências. Serve de base ao relatório (template IEEEtran em `RFM_TP3_26_27_GRP2/`).

- Horas em **UTC**. A VM está em WET, que em novembro coincide com UTC.
- Na VM, as evidências ficam em `~/tp3-evidencias/`.
- Na VM, as alterações à configuração ficam no ramo git `tp3-grupo` em `~/free5gc-compose`.

---

## ▶ PONTO DE SITUAÇÃO E COMO RETOMAR (atualizado a 27/11/2026, ~20:05Z)

**Entrega:** relatório no Overleaf (template IEEEtran em `RFM_TP3_26_27_GRP2/`), até **19/12/2026** pelo BlackBoard.

### Feito
- [x] Ambiente: VM, kernel 6.8, gtp5g 0.9.16, Docker, free5gc-compose v4.1.0 (secções 0 a 3)
- [x] Configuração do grupo: IMSI `imsi-208930000000202`, logs em debug, assinante na WebUI (secções 5 e 6)
- [x] O1 e comparação A/B com captura (secção 10, 10.1 e 10.2)
- [x] O2: PDU Session e PFCP, com PDR/FAR/TEIDs (secções 10.3 e 10.4)
- [x] O3: D1 = 8.8.8.8 passa por N9 e PSA-UPF; D2 = 1.0.0.1 sai no I-UPF (secção 11)

### Por fazer (por ordem)
1. **O4**: alterar o `specificPath` (proposta: `1.0.0.1/32` → **`9.9.9.9/32`**). Os passos estão abaixo.
2. **Tabela 2.3** (O1–O4 × NFs × interfaces × evidências × papel).
3. **2.4**: texto de 15 a 20 linhas (A/B; SMF→I-UPF/PSA-UPF e N3/N9/N6; D1/D2 e O4).
4. **Diagrama de sequência** baseado nas evidências (O1, O2, O3 D1/D2 e nota do O4), com legenda a apontar para frames e logs.
5. **Relatório LaTeX**: versão e commit, parâmetros do UE, configuração ULCL, tabela, A/B, D1/D2 antes e depois, diagrama, problemas encontrados.

### Estado em que ficou a VM
- A VM `RFM-TP3` foi **desligada** (`sudo poweroff`, 27/11 ~20:10Z). Os contentores têm `restart: no`, por isso **ao ligar a VM o cenário fica parado** e tem de se usar o `arranque.sh` (passo 4 abaixo). A última sessão do UE (IP 10.60.0.2) já não existe.
- `~/free5gc-compose` está no ramo `tp3-grupo`, commit `0efc8d5`. O `uerouting.yaml` ainda tem `1.0.0.1/32` (antes do O4).
- O `cert/nrf.pem` aparece como modificado porque o NRF o regenera ao arrancar. É normal e não se faz commit dele.

### Retomar, passo a passo
1. **Ligar a VM**, se estiver desligada: abrir o VirtualBox e arrancar a `RFM-TP3`, ou correr no Mac
   `/Applications/VirtualBox.app/Contents/MacOS/VBoxManage startvm RFM-TP3 --type=gui`.
   ⚠️ Não ligar a VM `qosi-tp3` ao mesmo tempo, porque as duas usam a porta 2222.
2. **Entrar:** `ssh rfm-tp3` (no Terminal do Mac).
3. **Verificar:** `uname -r` deve dar `6.8.0-151-generic` e `lsmod | grep gtp5g` deve mostrar o módulo.
4. **Ver se o cenário ainda está a correr:** `docker ps | wc -l` deve dar 16 linhas (15 contentores mais o cabeçalho).
   - Se a VM foi reiniciada, os contentores estão parados. Arrancar com captura:
     `~/tp3-evidencias/scripts/arranque.sh O4-antes` e depois lançar o UE com o comando que o script mostra no fim.
   - ⚠️ **Os IPs das NFs e os TEIDs mudam a cada `up`.** É preciso anotar os novos, que o script mostra.
5. Seguir o plano do O4 descrito abaixo.

### Plano do O4 (enunciado 2.2 / O4)
1. **Referência "antes"**: já existe (O3, secção 11, `evidencias/O3/`). Opcionalmente, repetir o ping a 9.9.9.9 *antes* da alteração, para mostrar que hoje vai por N9.
2. **Alteração:** em `config/ULCL/uerouting.yaml`, mudar **só** `dest: 1.0.0.1/32` para `dest: 9.9.9.9/32`. Fazer commit no ramo `tp3-grupo` ("O4: specificPath 1.0.0.1 -> 9.9.9.9") e guardar o `git diff`.
3. **Aplicar:** começar a captura e depois `docker compose -f docker-compose-ulcl.yaml restart free5gc-smf`. Verificar no `docker logs smf` que recarregou o `uerouting` e voltou a associar os UPFs. Depois **refazer a sessão do UE**: parar o nr-ue (`docker exec ueransim pkill -INT -x nr-ue`) e lançá-lo de novo. Editar o YAML não altera uma sessão já estabelecida.
   - Se o gNB ou o AMF se queixarem depois do restart do SMF, reiniciar também o contentor `ueransim`.
4. **Confirmar a regra carregada:** na captura, a PFCP Session Modification (EstablishULCL) para o I-UPF deve ter uma PDR com precedência 30 e `Flow Description: permit out ip from 9.9.9.9/32 to <IP UE>`.
5. **Testes:** `ping -I uesimtun0 -c 5 -s 111 8.8.8.8`, `-s 222 1.0.0.1` e `-s 333 9.9.9.9`. Analisar com
   `python3 -I ~/tp3-evidencias/scripts/trace_paths.py <pcap> "O4" 8.8.8.8:D1 1.0.0.1:D2 9.9.9.9:D3`, mais a contagem por interface (ver secção 11).
6. **Esperado:** 8.8.8.8 continua por N9; **1.0.0.1 passa a atravessar N9** e sai no PSA-UPF; **9.9.9.9 deixa de atravessar N9** e sai no I-UPF. Se algo falhar, documentar até ao último ponto observado.
7. No fim: `rsync` das evidências para o Mac (comando abaixo) e atualizar este registo.

### Comandos úteis
- Sincronizar as evidências para o Mac (correr na pasta TP3 do Mac):
  `rsync -a -e ssh rfm-tp3:tp3-evidencias/ evidencias/`
- WebUI no Mac: http://127.0.0.1:5050 (admin / free5gc)
- Parar tudo, se for preciso: `cd ~/free5gc-compose && docker compose -f docker-compose-ulcl.yaml down`. O assinante continua guardado no volume do MongoDB.
- Desligar a VM: `ssh rfm-tp3 'sudo poweroff'`

---

## 0. Ambiente

| Item | Valor |
|---|---|
| Host | MacBook Apple Silicon (arm64), macOS 27.2.1, 24 GB RAM |
| Hipervisor | VirtualBox 7.2.18 |
| VM | `RFM-TP3`: Ubuntu 24.04.5 LTS Desktop **ARM64**, 4 vCPU, 8 GB RAM, disco de 50 GB, rede NAT (IP 10.0.2.15) |
| Acesso | `ssh rfm-tp3` (alias no `~/.ssh/config` do Mac, para `neiva@127.0.0.1:2222`, chave `~/.ssh/rfm_tp3`) |
| WebUI a partir do Mac | http://127.0.0.1:5050, reencaminhada para a porta 5000 da VM (a 5000 do Mac é usada pelo AirPlay) |

**Porquê uma VM?** O UPF precisa do módulo de kernel `gtp5g`, que só existe em Linux. No macOS (e no Docker Desktop) não é possível carregá-lo.

## 1. Preparação da VM (27/11)

1. Criei a VM com o `VBoxManage` (plataforma ARM, EFI, VirtIO-SCSI) e instalei o Ubuntu a partir de `ubuntu-24.04.5-desktop-arm64.iso`. O SHA256 foi verificado contra o oficial (`2be09ca8…bd14`).
2. Instalei o `openssh-server`, criei uma chave dedicada (`~/.ssh/rfm_tp3`) e configurei `sudo` sem password para o `neiva` (`/etc/sudoers.d/neiva`).
3. **Problema com o DNS:** o DHCP do NAT entregou os DNS da eduroam (193.137.16.x). Ao mudar de rede deixaram de responder e o `apt` ficou bloqueado.
   **Correção:** `nmcli con mod netplan-enp0s8 ipv4.ignore-auto-dns yes ipv4.dns "1.1.1.1 8.8.8.8"`.
4. `apt upgrade` e instalação de build-essential, linux-headers, git, net-tools, tcpdump, tshark, wireshark, curl e iperf3.

## 2. Pré-requisitos: kernel e gtp5g (ponto 1 do enunciado)

- O free5gc-compose v4.1.0 diz no README: *"UPF only supports GTP5G versions 0.9.5"*.
- No código do UPF (`go-upf`, commit `9740983` usado no free5GC v4.1.0, ficheiro `internal/forwarder/gtp5g.go`) a verificação é **`0.9.5 ≤ versão < 0.10.0`**. O `master` do gtp5g (série 0.10) **não serve**.
- **Problema:** o Ubuntu 24.04.5 Desktop traz o kernel **7.0.0-44-generic**. O gtp5g **v0.9.16**, a última da série 0.9, **não compila** nesse kernel:
  ```
  src/gtpu/encap.c:85:47: error: passing argument 2 of 'setup_udp_tunnel_sock' from incompatible pointer type
  src/gtpu/encap.c:998:8: error: 'struct flowi4' has no member named 'flowi4_tos'
  ```
  Estas duas APIs mudaram nos kernels 6.18 e 7.0, e só a série 0.10 do gtp5g está adaptada.
- **Solução:** instalar o kernel GA do 24.04 (`linux-generic` → **6.8.0-151-generic**) e pô-lo como arranque por defeito:
  `GRUB_DEFAULT="Advanced options for Ubuntu>Ubuntu, with Linux 6.8.0-151-generic"` (cópia em `/etc/default/grub.bak`). O kernel 7.0 continua instalado como alternativa.
- gtp5g **v0.9.16** (commit `8d723c2`) compilado e instalado, com arranque automático em `/etc/modules-load.d/gtp5g.conf` (`udp_tunnel` + `gtp5g`):
  ```
  version:   0.9.16
  vermagic:  6.8.0-151-generic SMP preempt mod_unload modversions aarch64
  ```

## 3. Docker e free5gc-compose

- Docker Engine **29.10.1**, Docker Compose **v5.8.1** (repositório oficial da Docker). O `neiva` pertence ao grupo `docker`.
- `git clone https://github.com/free5gc/free5gc-compose.git && git checkout v4.1.0`
  - tag **v4.1.0**, commit **`af9bb2f9cf757d0b33e5d616c08a470d172a42d1`** (2025-09-11, "Merge pull request #159…")
- Imagens usadas (lista completa em `~/imagens-tp3.txt`), todas arm64:

| Imagem | ID |
|---|---|
| free5gc/amf:v4.1.0 | 14811d937db3 |
| free5gc/smf:v4.1.0 | d051ef19ea11 |
| free5gc/upf:v4.1.0 (i-upf e psa-upf) | 2ea1d80253b5 |
| free5gc/nrf / ausf / udm / udr / pcf / nssf / chf / nef / webui :v4.1.0 | ver `imagens-tp3.txt` |
| free5gc/ueransim:latest | b2515677513a (digest `sha256:b2515677…a791`) |
| mongo:4.4 | 4be76f674fc4 |

- Teste de arranque: os 15 contentores ficaram a correr e o SMF recebeu *PFCP Association Setup Accepted* do I-UPF (10.100.200.4) e do PSA-UPF (10.100.200.5).

## 4. Topologia ULCL (de `docker-compose-ulcl.yaml` e `config/ULCL/*`)

- Rede Docker `privnet` 10.100.200.0/24, bridge **`br-free5gc`**.
- `smfcfg.yaml`: `ulcl: true`, `gNB1 —(N3)— I-UPF —(N9)— PSA-UPF`. O pool de IPs do UE (10.60.0.0/16) está no PSA-UPF, e o I-UPF tem DNAI `mec`.
- `uerouting.yaml` (original): grupo `UE1`, topologia `gNB1→I-UPF→PSA-UPF` e **`specificPath: dest 1.0.0.1/32 → path [I-UPF]`**.
- Os dois UPFs correm `upf-iptables.sh`: MASQUERADE na `eth0` (saída N6) e FORWARD ACCEPT.
- O contentor `ueransim` arranca o **nr-gnb** como processo principal. O **nr-ue** é lançado com `docker exec`.

## 5. Configuração do grupo (ramo `tp3-grupo`)

| Commit | Descrição |
|---|---|
| `7f7e575` | baseline v4.1.0 (sem alterações) |
| `0efc8d5` | IMSI do grupo + logs em `debug` |

Alterações (`git diff 7f7e575 0efc8d5`):
- `config/uecfg-ulcl.yaml`: `supi: "imsi-208930000000202"`
- `config/ULCL/uerouting.yaml`: `members: - imsi-208930000000202`
- `config/amfcfg.yaml`, `config/ULCL/smfcfg.yaml`, `config/ULCL/upfcfg-i-upf.yaml`, `config/ULCL/upfcfg-psa-upf.yaml`: `logger.level: info → debug`

Parâmetros **não secretos** do UE: SUPI `imsi-208930000000202`, MCC 208, MNC 93, DNN `internet`, S-NSSAI SST 1 / SD 010203 (e 112233), sessão IPv4, IMEI 356938035643803.
*(K e OPc são os valores de teste por defeito do free5GC e não entram no relatório.)*

## 6. Registo do assinante no free5GC

- Feito pela API REST da WebUI (o mesmo pedido que o formulário faz): `POST /api/login` (admin/free5gc) e depois `POST /api/subscriber/imsi-208930000000202/20893` → **HTTP 201**.
- Valores iguais aos do formulário por defeito da WebUI v4.1.0: 5G-AKA, AMF 8000, SQN 000000000023, slices 1/010203 (por defeito) e 1/112233.
- JSON enviado: `~/tp3-evidencias/subscriber-imsi-208930000000202.json`

## 7. Arranque do cenário ULCL

- `docker compose -f docker-compose-ulcl.yaml up -d` às **19:23:23Z** (`t0_compose_up.txt`)
- 19:23:24.936Z: o AMF recebe *NGSetupRequest* do gNB (10.100.200.16) e envia *NG-Setup response*.

## 8. Ensaio preliminar (ensaio 0): primeiro registo, sem captura

> Foi o primeiro teste, para confirmar que tudo funcionava. Os logs estão em `evidencias/ensaio0-preliminar/`. A comparação A/B oficial é a da **Execução 1** (secção 10), que tem captura de pacotes.

- Comando: `docker exec -d ueransim sh -c "./nr-ue -c config/uecfg.yaml > /tmp/ue-A.log 2>&1"` às **19:45:47.387Z**
- Sequência no AMF (`ensaio0-preliminar/amf.log`):

| Hora (Z) | Evento |
|---|---|
| 19:45:47.419 | NGAP InitialUEMessage → **Registration Request** (Initial Registration). Criado AmfUe com GUTI `20893cafe0000000001` |
| 19:45:47.444 | **Authentication Request** (NGAP Downlink NAS Transport) |
| 19:45:47.446 | Authentication Response (NGAP Uplink NAS Transport) |
| 19:45:47.461 | **Security Mode Command**. SUPI resolvido: `imsi-208930000000202` |
| 19:45:47.462 | Security Mode Complete |
| 19:45:47.548 | GUTI mantido `20893cafe0000000001` → **Registration Accept** (NGAP Initial Context Setup Request) |
| 19:45:47.549 | InitialContextSetupResponse; Registration Complete (UE) |

- UE (`tentativaA/ue.log`): SQN recebido 000000000023, integridade NIA2, cifra NEA0, *Initial Registration is successful* às 19:45:47.549.
- Sessão PDU: *PDU Session Establishment Accept* às 19:45:47.857, PSI 1, **IP do UE 10.60.0.1** (`uesimtun0`).
- I-UPF: sessão PFCP com 6 PDR, 6 FAR, 3 QER e 5 URR (19:45:57).
- Teste rápido: `ping -I uesimtun0 8.8.8.8` → 3/3 respostas, RTT médio 24,6 ms.
- Logs guardados: `evidencias/ensaio0-preliminar/{ue,ueransim,amf,smf,i-upf,psa-upf}.log`

## 9. Instrumentação: captura de pacotes

- Todo o tráfego entre NFs passa pela bridge Docker **`br-free5gc`**, por isso basta uma captura nesse ponto para apanhar N2 (NGAP/SCTP 38412), N4 (PFCP/UDP 8805), N3/N9 (GTP-U/UDP 2152), SBI (HTTP/2, 8000) e a saída N6 dos UPFs.
- Para a captura começar antes de qualquer NF: `docker compose -f docker-compose-ulcl.yaml create` (cria a rede e a bridge), depois
  `sudo tcpdump -i br-free5gc -U -s 0 -w capturas/execucao1_br-free5gc.pcap "not port 27017"` (exclui o MongoDB), depois `docker compose ... up -d`.
- Para descodificar, usei `tshark -o nas-5gs.null_decipher:TRUE`. A cifra é NEA0 (nula), por isso as mensagens NAS protegidas podem ser lidas.
- **IPs na Execução 1** (atribuídos pelo Docker; mudam a cada `up`):

| NF | IP | | NF | IP |
|---|---|---|---|---|
| gNB (ueransim) | 10.100.200.15 | | SMF | 10.100.200.14 |
| AMF | 10.100.200.6 | | I-UPF | 10.100.200.4 |
| NRF | 10.100.200.3 | | PSA-UPF | 10.100.200.5 |

- **Como distinguir as interfaces na captura:** gNB(.15)↔I-UPF(.4) é **N3**; I-UPF(.4)↔PSA-UPF(.5) é **N9**; SMF(.14)↔UPFs é **N4**; gNB(.15)↔AMF(.6) é **N2**. O I-UPF usa o mesmo IP para N3 e N9.

## 10. Execução 1: Tentativas A e B com captura (O1, O2, ponto 2.1.5)

Ficheiros: `evidencias/execucao1/` (logs) e `evidencias/capturas/execucao1_*` (pcap e resumos `*_ngap_nas.txt` e `*_pfcp.txt`).

| Momento | Hora (Z) |
|---|---|
| `compose up` (com captura já ativa) | 19:53:15.003 |
| NGSetupRequest/Response (gNB↔AMF) | 19:53:15.986 |
| PFCP Association Setup (SMF→I-UPF e PSA-UPF) | 19:53:16.941 |
| **Tentativa A**: arranque do nr-ue | 19:53:46.050 |
| **Tentativa B**: nr-ue terminado com SIGINT (equivale a Ctrl+C) | 19:54:06.881 |
| **Tentativa B**: novo arranque do nr-ue | 19:54:10.014 |

Comandos da Tentativa B: `docker exec ueransim pkill -INT -x nr-ue`, seguido do mesmo `docker exec -d ueransim sh -c "./nr-ue ..."`. O nr-gnb e as NFs continuaram a correr.

### 10.1 Sequência NGAP/NAS na captura (N2)

| Tentativa A (frame, hora) | Tentativa B (frame, hora) | Mensagem NGAP / NAS |
|---|---|---|
| — | #2152 19:54:08.600 | **UEContextReleaseRequest** (gNB deteta a perda do UE) |
| — | #2189 19:54:08.617 | **UEContextReleaseCommand** |
| — | #2190 19:54:08.618 | **UEContextReleaseComplete** |
| #481 19:53:46.083 | #2200 19:54:10.035 | InitialUEMessage / **Registration request** |
| #621 19:53:46.102 | #2325 19:54:10.047 | DownlinkNASTransport / **Authentication request** |
| #625 19:53:46.103 | #2326 19:54:10.048 | UplinkNASTransport / Authentication response |
| #727 19:53:46.111 | #2434 19:54:10.055 | DownlinkNASTransport / **Security mode command** |
| #729 19:53:46.112 | #2436 19:54:10.056 | UplinkNASTransport / Security mode complete |
| #1302 19:53:46.162 | #2515 19:54:10.063 | InitialContextSetupRequest / **Registration accept** |
| #1303 19:53:46.162 | #2516 19:54:10.063 | InitialContextSetupResponse |
| #1331 19:53:46.368 | #2533 19:54:10.264 | Registration complete + UL NAS transport / **PDU session establishment request** |
| #1332 19:53:46.369 | #2735 19:54:10.309 | Configuration update command |
| #1822 19:53:46.472 | #3255 19:54:10.416 | PDUSessionResourceSetupRequest / **PDU session establishment accept** |
| #1824 19:53:46.472 | #3257 19:54:10.417 | PDUSessionResourceSetupResponse |

**Três mensagens consecutivas para comparar (O1.3):** Registration request → Authentication request → Security mode command. A ordem é **igual** em A e em B.

### 10.2 Diferenças entre A e B

| Aspeto | Tentativa A | Tentativa B |
|---|---|---|
| Antes do registo | — | gNB → AMF: **UEContextReleaseRequest** cerca de 1,7 s depois do SIGINT. O AMF liberta só a ligação N2 e **mantém o UE em GMM-Registered** (`Release Ue Context in GMM-Registered … N2 Connection Release`) |
| Contexto no AMF | `New AmfUe [guti:20893cafe0000000001]` | **Sem "New AmfUe"**: o AMF reutiliza o contexto existente |
| RegistrationType | Initial Registration | Initial Registration. O UERANSIM não guarda o GUTI entre execuções e por isso volta a enviar SUCI |
| 5G-GUTI | `20893cafe0000000001` | `20893cafe0000000001` (*Use original GUTI*) |
| RAN UE NGAP ID | 1 | **2** |
| Sessão PDU antiga | — | Na nova PDU Session Establishment com o mesmo PSI 1, o AMF pede ao SMF **Release SM Context** (19:54:10.273). O SMF envia **PFCP Session Deletion** aos dois UPFs e liberta o IP 10.60.0.1 |
| IP do UE | **10.60.0.1** | **10.60.0.2** (o pool atribui o endereço seguinte) |
| Sessões PFCP (SEID do SMF) | 0x1 (I-UPF), 0x2 (PSA-UPF) | 0x3 (I-UPF), 0x4 (PSA-UPF) |
| Tempo Registration request → accept | 79 ms | 28 ms |

Nota: o enunciado diz que *"não se pressupõe que a sequência seja diferente"*. De facto, a sequência NAS principal é igual. As diferenças estão no que acontece **à volta** dela: a libertação N2 antes do novo registo, a reutilização do contexto no AMF e a libertação da sessão PDU antiga.

### 10.3 PDU Session e PFCP/N4 (O2), da Tentativa A

| Hora (Z) | Evento (SMF / captura) |
|---|---|
| 19:53:46.394 | SMF: *Receive Create SM Context Request* (Nsmf_PDUSession, AMF .6 → SMF) |
| 19:53:46.412 | SMF: **Allocated UE IP address: 10.60.0.1** |
| 19:53:46.450 | SMF: *Has default path* / *Has pre-config ULCL paths* (vem do `uerouting.yaml`) |
| 19:53:46.452 | #1749/#1750 **PFCP Session Establishment Request** → PSA-UPF (SEID 0x2) e I-UPF (SEID 0x1) |
| 19:53:46.453 | #1763/#1765 Session Establishment Response (os dois aceitam) |
| 19:53:46.475 | #1857 **PFCP Session Modification** → I-UPF (*AN UPF*: instala o TEID do gNB para o downlink N3) |
| 19:53:46.477 | SMF: *Add PSAAndULCL → EstablishULCL*; #1862 **PFCP Session Modification** → I-UPF (regras ULCL) |
| 19:53:56.455 → | PFCP Session Report a cada 10 s (URR, `urrPeriod: 10`) |

- No I-UPF, a sessão ficou com **6 PDR, 6 FAR, 3 QER e 5 URR** (`execucao1/i-upf.log`).
- Aviso do SMF `Duplicate URR creation` às 19:53:46.478. É inofensivo, mas convém mencioná-lo.

### 10.4 Regras PFCP da sessão ativa (Tentativa B, UE 10.60.0.2), da captura `execucao1_br-free5gc.pcap`

Decodificadas com `tshark -r execucao1_br-free5gc.pcap -Y "frame.number==N" -V` (frames #3164, #3165, #3288, #3291).

**Túneis GTP-U (F-TEID / Outer Header Creation):**

| Interface | Sentido | Destino do túnel | TEID | Origem da informação |
|---|---|---|---|---|
| N3 | UL gNB → I-UPF | 10.100.200.4 | **0x6** | F-TEID na PDR 7 do I-UPF (#3165) |
| N3 | DL I-UPF → gNB | 10.100.200.15 | **0x2** | OHC na FAR 8 do I-UPF (Modification #3288, depois do PDUSessionResourceSetupResponse) |
| N9 | UL I-UPF → PSA-UPF | 10.100.200.5 | **0x6** | OHC na FAR 7 do I-UPF / F-TEID na PDR 5 do PSA-UPF (#3164) |
| N9 | DL PSA-UPF → I-UPF | 10.100.200.4 | **0x5** | OHC na FAR 6 do PSA-UPF / F-TEID na PDR 8 do I-UPF |

**I-UPF** (SEID 0x3):

| PDR | Prec. | Origem (PDI) | Filtro SDF | → FAR | Ação da FAR |
|---|---|---|---|---|---|
| 7 | 255 | Access, TEID 0x6 | any → UE | 7 | Core, **GTP para PSA-UPF TEID 0x6** (N9): percurso predefinido UL |
| 8 | 255 | Core, TEID 0x5 | any → UE | 8 | Access, GTP para gNB TEID 0x2 (N3): DL vindo de N9 |
| 9/10 | 128 | Access/Core | 1.1.1.1/32 | 9/10 | Igual a 7/8. É a *flow rule* QoS do assinante (5QI 8), que não é ULCL |
| **11** | **30** | Access, TEID 0x6 | **1.0.0.1/32 → 10.60.0.2** | **11** | **Core, sem Outer Header Creation**: desencapsula e envia para **N6 local** (specificPath) |
| **12** | 255 | Core, **sem TEID**, UE IP 10.60.0.2 | — | 12 | Access, GTP para gNB TEID 0x2: DL que entra por N6 no I-UPF |

As PDR 11 e 12 são criadas na 2.ª Session Modification (#3291), a seguir a `EstablishULCL` no SMF. A precedência 30 é mais prioritária do que 255, por isso o tráfego para 1.0.0.1 é apanhado antes da regra predefinida.

**PSA-UPF** (SEID 0x4):

| PDR | Prec. | Origem | Filtro | → FAR | Ação |
|---|---|---|---|---|---|
| 5 | 255 | Access(N9), TEID 0x6 | any → UE | 5 | Core (N6): desencapsula e encaminha para a Internet |
| 6 | 255 | Core, UE IP 10.60.0.2 | any → UE | 6 | Access, GTP para I-UPF TEID 0x5 (N9 DL) |
| 7/8 | 128 | | 1.1.1.1/32 | 7/8 | Igual (flow rule QoS) |

*Nota:* o tshark mostra a descrição da Outer Header Creation como "N19 Indication (256)". É um problema de descodificação do valor 0x0100 (GTP-U/UDP/IPv4). O TEID e o IP estão corretos.

## 11. O3: tráfego para D1 (percurso predefinido) e D2 (specificPath)

**Destinos:**
- **D1 = 8.8.8.8**: não está em nenhum `specificPath`, por isso segue o percurso predefinido gNB → I-UPF → PSA-UPF → N6.
- **D2 = 1.0.0.1**: corresponde ao `specificPath: dest 1.0.0.1/32 → path [I-UPF]` do `uerouting.yaml`. Os dois são públicos e respondem a ping.

**Rotas nos UPFs** (`docker exec <upf> ip route`): os dois têm `default via 10.100.200.1 dev eth0` (N6 através da bridge Docker, com MASQUERADE de `upf-iptables.sh`) e `10.60.0.0/16 dev upfgtp`. Por isso o I-UPF consegue fazer a saída N6 e receber a resposta.

**Captura em três pontos ao mesmo tempo:**
- `capturas/O3_br-free5gc.pcap`: `sudo tcpdump -i br-free5gc …` (N3, N9 e N6 de ambos os UPFs)
- `capturas/O3_i-upf_upfgtp.pcap`: `sudo nsenter -t <PID i-upf> -n tcpdump -i upfgtp` (pacotes desencapsulados pelo gtp5g do I-UPF)
- `capturas/O3_psa-upf_upfgtp.pcap`: o mesmo, no PSA-UPF

**Comandos** (no UE, contentor `ueransim`, IP 10.60.0.2), em `O3/ping_D1_D2.txt`:

| Teste | Comando | Início (Z) | Resultado |
|---|---|---|---|
| D1 | `ping -I uesimtun0 -c 5 -s 111 8.8.8.8` | 19:59:44.359 | 5/5, RTT médio **24,6 ms** |
| D2 | `ping -I uesimtun0 -c 5 -s 222 1.0.0.1` | 19:59:50.445 | 5/5, RTT médio **16,1 ms** |

Usei payloads diferentes (111 e 222 bytes) para distinguir os testes na captura: 197 B e 308 B dentro do GTP, 153 B e 264 B em N6.

**Percurso observado, seq 1** (`O3/analise_percursos_br.txt`, gerado por `scripts/trace_paths.py`):

D1 (8.8.8.8):
```
#13 19:59:44.400 N3 gNB->I-UPF      TEID 0x6  10.60.0.2->8.8.8.8   req
#16 19:59:44.400 N9 I-UPF->PSA-UPF  TEID 0x6  10.60.0.2->8.8.8.8   req
#19 19:59:44.400 N6 PSA-UPF->8.8.8.8 (sem GTP) 10.100.200.5->8.8.8.8 req   (NAT no PSA-UPF)
#20 19:59:44.425 N6 8.8.8.8->PSA-UPF          8.8.8.8->10.100.200.5 reply
#21 19:59:44.425 N9 PSA-UPF->I-UPF  TEID 0x5  8.8.8.8->10.60.0.2   reply
#22 19:59:44.425 N3 I-UPF->gNB      TEID 0x2  8.8.8.8->10.60.0.2   reply
```
D2 (1.0.0.1):
```
#69 19:59:50.495 N3 gNB->I-UPF      TEID 0x6  10.60.0.2->1.0.0.1   req
#72 19:59:50.495 N6 I-UPF->1.0.0.1  (sem GTP) 10.100.200.4->1.0.0.1 req   (NAT no I-UPF)
#73 19:59:50.512 N6 1.0.0.1->I-UPF            1.0.0.1->10.100.200.4 reply
#74 19:59:50.512 N3 I-UPF->gNB      TEID 0x2  1.0.0.1->10.60.0.2   reply
```

**Contagem por interface** (5 pedidos + 5 respostas), em `O3/contagem_por_interface.txt`:

| Destino | N3 | **N9** | N6 no I-UPF | N6 no PSA-UPF |
|---|---|---|---|---|
| D1 8.8.8.8 | 10 | **10** | 0 | **10** |
| D2 1.0.0.1 | 10 | **0** | **10** | 0 |

**Interface `upfgtp` de cada UPF** (`O3/analise_upfgtp.txt`): no I-UPF aparecem **só** os 10 pacotes do D2 (10.60.0.2↔1.0.0.1). No PSA-UPF aparecem **só** os 10 pacotes do D1 (10.60.0.2↔8.8.8.8). O tráfego do D1 atravessa o I-UPF de túnel para túnel (N3→N9) sem ser desencapsulado.

**Conclusões do O3:**
1. O D1 segue o percurso predefinido gNB → I-UPF → **N9** → PSA-UPF → N6. Corresponde às PDR 7 e 8 (prec. 255) do I-UPF e às PDR 5 e 6 do PSA-UPF.
2. O D2 é classificado no I-UPF pela **PDR 11 (prec. 30, SDF 1.0.0.1/32)** e sai por **N6 diretamente no I-UPF** (FAR 11 sem encapsulamento). **Não passa pelo N9 nem pelo PSA-UPF** (0 pacotes). O regresso entra pela PDR 12 (Core, UE IP) e volta ao gNB pelo TEID 0x2.
3. Isto é **evidência de percurso** de *local breakout* (ULCL), e não apenas uma linha no YAML, como pede a nota da tabela 2.3. O RTT do D2 é cerca de 8 ms menor, por evitar o salto N9 (indicativo apenas, porque os destinos são diferentes).
4. Não houve falhas de conectividade: os dois destinos ficaram acessíveis.

---

## Problemas encontrados (resumo para o relatório)

| # | Problema | Causa | Solução |
|---|---|---|---|
| 1 | O gtp5g v0.9.16 não compila | Kernel 7.0 (APIs `flowi4_tos` e `setup_udp_tunnel_sock` alteradas) | Kernel GA 6.8.0-151 por defeito no GRUB |
| 2 | O UPF v4.1.0 rejeita o gtp5g 0.10.x | Verificação `0.9.5 ≤ v < 0.10.0` no go-upf | Usar o gtp5g v0.9.16 |
| 3 | `apt` bloqueado | DNS da eduroam herdados por DHCP | DNS fixo 1.1.1.1 / 8.8.8.8 |

## Pendente

- [x] Capturas PFCP (N4) e GTP-U (N3/N9) na `br-free5gc`
- [x] Tentativa B (novo registo do mesmo UE) e comparação A/B
- [x] Extrair PDR/FAR e TEIDs concretos do pcap para O2 (N3/N9)
- [x] O3: D1 (8.8.8.8, I-UPF→PSA-UPF) e D2 (1.0.0.1, specificPath [I-UPF])
- [ ] O4: alterar o prefixo da regra specificPath, reiniciar o SMF e repetir os testes
- [ ] Tabela O1–O4, diagrama de sequência e relatório
