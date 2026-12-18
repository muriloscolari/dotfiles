function cat --description "cat que mostra imagens no terminal (kitty)"
    # Fora de sessão interativa, em pipe/redirect ou em script: cat normal
    if not status is-interactive
        command cat $argv
        return
    end
    if not isatty stdout
        command cat $argv
        return
    end

    # Sem argumentos ou com flags (-n, -A, ...): cat normal
    if test (count $argv) -eq 0
        command cat
        return
    end
    for a in $argv
        if string match -qr '^-' -- $a
            command cat $argv
            return
        end
    end

    # Separa imagens do resto: imagens vão pro kitten icat, resto pro cat
    set -l imgs
    set -l others
    for f in $argv
        set -l mime
        if test -f $f; and command -q file
            set mime (file --mime-type -b -- $f)
        end
        if test -f $f; and string match -qr '^image/' -- "$mime"
            set -a imgs $f
        else if test -f $f; and string match -qir '\.(png|jpe?g|gif|webp|bmp|tiff?|svg|ico|avif|heic)$' -- $f
            set -a imgs $f
        else
            set -a others $f
        end
    end

    if set -q imgs[1]
        kitty +kitten icat --align left $imgs
    end
    if set -q others[1]
        command cat $others
    end
end
