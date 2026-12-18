function limpar-cache --description "Limpa os caches do pacman e do yay"
    echo "==> Espaço livre antes:"
    df -h /

    echo "==> Limpando cache do pacman (mantendo apenas a última versão)..."
    sudo paccache -rk1
    sudo paccache -ruk0

    echo "==> Limpando cache do yay..."
    yay -Sc --noconfirm
    rm -rf ~/.cache/yay/*

    echo "==> Espaço livre depois:"
    df -h /
end
