# Instalar o NixOS no ASUS TUF Gaming F16

Checklist para instalar o NixOS no laptop novo (Intel Core 5 + RTX 3050) usando
a config `Asus-TUF` deste repositório. Antes, teste o hardware com o
[TEST-ASUS-TUF.md](TEST-ASUS-TUF.md).

A config já está pronta em `hosts/Asus-TUF/`. O que muda de máquina para máquina:

- `hardware-configuration.nix`: hoje é um arquivo provisório que **bloqueia o
  rebuild** até ser gerado no laptop.
- Os endereços das placas de vídeo em `gpu.nix`.
- `system.stateVersion` em `configuration.nix`.

## Antes de instalar

- [ ] Se o disco do Lenovo antigo sobreviveu, salvar o que não está no git:
  `~/.ssh`, banco do KeePass, `~/trabalho-bi` e o conteúdo do `/mnt/HOME`
  dele.

## Instalação (instalador gráfico do NixOS 26.05)

- [ ] Criar o usuário com o nome **`jolitp`**, igual ao da config.
- [ ] Instalar em modo **UEFI**, que é o que o `bootloader.nix` espera.
- [ ] Em "Desktop", escolher **No desktop**, porque o KDE vem da config.
- [ ] Se ativar a criptografia de disco, anotar que vai precisar copiar a linha
  `luks` depois (passo abaixo).

## Primeiro boot: baixar o repositório

- [ ] Conectar na internet.
- [ ] Abrir um shell com git e just:

  ```sh
  nix-shell -p git just
  ```

- [ ] Clonar o repositório por https (ele é público, não precisa de chave SSH):

  ```sh
  git clone https://github.com/jolitp/dotfiles ~/dotfiles
  ```

## Ajustar para o hardware

- [ ] Gerar o arquivo de hardware de verdade (substitui o provisório):

  ```sh
  sudo nixos-generate-config --show-hardware-config > ~/dotfiles/hosts/Asus-TUF/hardware-configuration.nix
  ```

- [ ] Abrir o `configuration.nix` que o instalador gerou:

  ```sh
  cat /etc/nixos/configuration.nix
  ```

  - [ ] Se tiver `boot.initrd.luks.devices...`, copiar para
    `hosts/Asus-TUF/configuration.nix`.
  - [ ] Conferir se o `system.stateVersion` é `"26.05"`. Se for outro valor,
    trocar em `hosts/Asus-TUF/configuration.nix`.
  - [ ] Se tiver `swapDevices` ou um swapfile, copiar também.

- [ ] Ver os endereços das placas de vídeo:

  ```sh
  nix shell nixpkgs#pciutils -c lspci -D -d ::03xx
  ```

  - [ ] Conferir se eles batem com os de `hosts/Asus-TUF/gpu.nix`:
    `intelBusId = "PCI:0:2:0"` e `nvidiaBusId = "PCI:1:0:0"`.
  - [ ] Se forem diferentes, converter assim: `0000:01:00.0` vira `"PCI:1:0:0"`.
    Os números estão em hexadecimal: `0000:0a:00.0` vira `"PCI:10:0:0"`.

- [ ] Criar a pasta compartilhada pelo Samba:

  ```sh
  mkdir -p ~/trabalho-bi
  ```

- [ ] **Adicionar tudo ao git.** O flake ignora arquivo que o git não conhece:

  ```sh
  cd ~/dotfiles && git add -A
  ```

## Aplicar a config

Na primeira vez, o flake ainda não está ativado e o nome da máquina ainda é
`nixos`, então o comando é diferente do normal:

- [ ] Aplicar a config para o próximo boot:

  ```sh
  sudo NIX_CONFIG="experimental-features = nix-command flakes" nixos-rebuild boot --flake ~/dotfiles#Asus-TUF
  ```

  Se aparecer *"hardware-configuration.nix is still the placeholder"*, o
  arquivo de hardware não foi gerado ou não foi adicionado ao git.

- [ ] Reiniciar. A partir daqui o flake fica ativado pela própria config, a
  máquina passa a se chamar `Asus-TUF` e o `just rebuild_system` funciona
  normal.
- [ ] Instalar o home-manager (só na primeira vez):

  ```sh
  nix run home-manager/release-26.05 -- switch -b backup --flake ~/dotfiles#jolitp
  ```

- [ ] Depois disso, usar `just rebuild_home` normalmente.

## Depois

- [ ] Gerar uma chave SSH e adicionar no GitHub:

  ```sh
  ssh-keygen -t ed25519
  ```

- [ ] Trocar o remote para SSH, para conseguir dar push:

  ```sh
  git remote set-url origin git@github.com:jolitp/dotfiles.git
  ```

- [ ] Commitar o `hardware-configuration.nix` e o que mais tiver mudado.
- [ ] Testar a RTX 3050. A placa só liga quando um programa é aberto com
  `nvidia-offload`:

  ```sh
  nvidia-offload glxinfo | grep renderer
  ```

- [ ] Testar o `asusctl` (perfis de ventoinha, LED do teclado e limite de carga
  da bateria):

  ```sh
  asusctl profile -l
  ```
