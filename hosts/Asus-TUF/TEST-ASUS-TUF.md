# Testar o ASUS TUF Gaming F16 antes de instalar

Checklist para conferir o hardware do laptop novo antes de apagar o sistema de
fábrica. Se a compra foi online, há **7 dias** para devolver pelo direito de
arrependimento.

Quase tudo dá para testar pelo pendrive do NixOS, em modo live, sem instalar
nada. Depois de testar, siga o [INSTALL-ASUS-TUF.md](INSTALL-ASUS-TUF.md).

## Ao receber

- [ ] A caixa e o notebook estão sem amassados ou riscos.
- [ ] A dobradiça abre firme, sem rangido.
- [ ] O carregador veio junto e carrega o notebook (a luz de carga acende).

## Na BIOS (F2 ao ligar)

- [ ] O processador, os 16GB de RAM e o SSD de 512GB batem com o anúncio.
- [ ] Anotar a versão da BIOS.
- [ ] **Desligar o Secure Boot.** O pendrive do NixOS não dá boot com ele
  ligado.

## Pelo pendrive do NixOS

Abrir um terminal com as ferramentas de teste:

```sh
nix-shell -p smartmontools stress-ng s-tui pciutils memtester
```

### Peças batem com o anúncio

- [ ] Processador:

  ```sh
  lscpu | grep "Model name"
  ```

- [ ] Memória (deve mostrar cerca de 15Gi):

  ```sh
  free -h
  ```

- [ ] Placas de vídeo (deve listar uma Intel e uma NVIDIA RTX 3050).
  **Anotar os endereços**, que vão no `hosts/Asus-TUF/gpu.nix`:

  ```sh
  lspci -D -d ::03xx
  ```

- [ ] Tela de 144Hz: conferir em Configurações do Sistema → Tela.

### SSD novo de verdade

- [ ] Rodar:

  ```sh
  sudo smartctl -a /dev/nvme0n1
  ```

  O certo é:

  - `Power On Hours` perto de 0
  - `Media and Data Integrity Errors: 0`
  - `Percentage Used: 0%`

### Bateria

- [ ] Rodar o comando abaixo. O `energy-full` deve estar perto do
  `energy-full-design`.

  ```sh
  upower -i $(upower -e | grep BAT)
  ```

### Memória

- [ ] Rodar o teste. Leva alguns minutos e deve terminar sem `FAILURE`:

  ```sh
  sudo memtester 12G 1
  ```

### Aquecimento e estabilidade

- [ ] Rodar `s-tui` e ativar o modo Stress por 10 a 15 minutos. O notebook não
  pode desligar nem travar, e a CPU deve ficar abaixo de cerca de 95°C.
- [ ] A RTX 3050 não dá para testar pesado agora, porque o pendrive usa um
  driver genérico. Ela fica para depois da instalação.

### Tela

- [ ] Abrir no Firefox um site de pixel morto, em tela cheia (F11), e passar
  pelas cores preto, branco, vermelho, verde e azul. Procurar pontos que não
  mudam de cor.
- [ ] Com a tela toda preta, ver se vaza luz nos cantos.

### Teclado e touchpad

- [ ] Testar todas as teclas num site de teste de teclado.
- [ ] Testar a luz do teclado.
- [ ] Testar os cliques, a rolagem com dois dedos e o zoom com pinça no
  touchpad.

### Som, microfone e câmera

- [ ] Alto-falantes (tem que sair som dos dois lados):

  ```sh
  speaker-test -c2 -t wav
  ```

- [ ] Microfone (grava 5 segundos e toca de volta):

  ```sh
  arecord -d 5 teste.wav && aplay teste.wav
  ```

- [ ] Entrada de fone: testar com um fone.
- [ ] Câmera: abrir no Firefox um site de teste de webcam.

### Portas e conexões

- [ ] Todas as portas USB, com um pendrive ou mouse.
- [ ] USB-C, inclusive se ele carrega o notebook.
- [ ] HDMI, ligado num monitor.
- [ ] Cabo de rede, se o notebook tiver a porta.
- [ ] Wi-Fi.
- [ ] Bluetooth.

## Se algo falhar

Devolver ou trocar dentro dos 7 dias, antes de instalar o NixOS.
