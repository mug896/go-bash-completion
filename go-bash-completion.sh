_init_comp_wordbreaks()
{
    if [[ $PROMPT_COMMAND =~ ^:[^\;]+\;COMP_WORDBREAKS ]]; then
        [[ $PROMPT_COMMAND =~ ^:\ ([^;]+)\; ]]
        [[ ${BASH_REMATCH[1]} != "${COMP_WORDS[0]}" ]] && eval "${PROMPT_COMMAND%%$'\n'*}"
    fi
    if ! [[ $PROMPT_COMMAND =~ ^:[^\;]+\;COMP_WORDBREAKS ]]; then
        PROMPT_COMMAND=": ${COMP_WORDS[0]};COMP_WORDBREAKS=${COMP_WORDBREAKS@Q};\
        "$'PROMPT_COMMAND=${PROMPT_COMMAND#*$\'\\n\'}\n'$PROMPT_COMMAND
    fi
}
_go() 
{
    _init_comp_wordbreaks
    [[ $COMP_WORDBREAKS != *","* ]] && COMP_WORDBREAKS+=","

    local IFS=$' \t\n' cur cur_o prev prev_o preo opt
    local cmd=$1 words hcmd hcmd2 sed_cmd sed_opt help arr i v
    local comp_line2=${COMP_LINE:0:$COMP_POINT}

    cur=${COMP_WORDS[COMP_CWORD]} cur_o=$cur
    [[ ${comp_line2: -1} = " " || $COMP_WORDBREAKS == *"$cur"* ]] && cur=""
    prev=${COMP_WORDS[COMP_CWORD-1]} prev_o=$prev
    [[ $prev == [,=] ]] && prev=${COMP_WORDS[COMP_CWORD-2]}
    eval arr=( $comp_line2 ) 2> /dev/null
    for (( i = ${#arr[@]} - 1; i > 0; i-- )); do
        if [[ ${arr[i]} == -* ]]; then
            preo=${arr[i]%%[^[:alnum:]_-]*}
            [[ ($preo == ${comp_line2##*[ ]}) && ($preo == $cur_o) ]] && preo=""
            break
        fi
    done

    hcmd=$( echo ${comp_line2% *} | sed -En 's/ +-.*$//; s/^'"$cmd"' (help)?/'"$cmd"' help /; p' );
    hcmd2=$( echo ${comp_line2% *} | sed -En 's/^'"$cmd"' tool -n /'"$cmd"' tool /; s/ -.*$//; s/$/ --help/; p' );
    sed_cmd='sed -En '\''/^((The )?[Cc]ommands are:|Registered analyzers:)$/{ n; :X n; s/^[[:blank:]]*([^[:blank:]]+).*/\1/p; tX }'\'
    read -rd '' sed_opt <<\@
    sed -En -e '1bZ' -e 's/^[[:blank:]]+(-[[:alnum:]_-]+).*/\1/; TX; p; b' \
        -e ':X /^The -/!b; :Y s/ flag/&/; tZ; N; bY' \
        -e ':Z s/(.*)([^[:alnum:]]-[[:alnum:]_-]+)(.*)/\2\n\1/; /-[[:alnum:]_-]+\n$/{ s/[^[:alnum:]\n_-]//g; p; b}; tZ'
@
    if [[ ${COMP_WORDS[1]} == "env" ]]; then
        local environ=$( go help environment | sed -En 's/^\t([A-Z_]+)/\1/; tX; b; :X s/, /\n/g; p' )
    fi

    if [[ $cur == -* ]]; then
        if [[ ${COMP_WORDS[1]} == tool ]]; then
            words=$( eval "$hcmd2 |& $sed_opt" )
            if [[ "${hcmd2%% cgo*} cgo" == "$cmd tool cgo" ]]; then 
                words=${words/--/}
                words=${words/-fgo-pkgpath/}
                words=${words/-fgo-prefix/}
            fi
        else
            words=$( eval "$hcmd |& $sed_opt" )
            case ${COMP_WORDS[1]} in
                vet) words+=$'\n'$( eval "go tool vet help | $sed_opt" ) ;;&
                fix) words+=$'\n'$( eval "go tool fix help | $sed_opt" ) ;;&
                test) words+=$'\n'$( go help testflag | sed -En 's/^\t(-[^[:blank:]]+).*/\1/p') ;;&
                clean | get | install | list | run | test | vet | fix | generate)
                    words+=$'\n'$( eval "$cmd help build |& $sed_opt" ) ;;
            esac
        fi
    elif [[ $prev == -* || "," == @($cur_o|$prev_o) ]]; then
        [[ $prev == -* ]] && opt=$prev || opt=$preo
        if [[ $opt == -buildmode ]]; then
            words=$( go help buildmode | sed -En 's/^\t-buildmode=([^[:blank:]]+).*/\1/p' )
        elif [[ $opt == "-w" && ${COMP_WORDS[1]} == env ]]; then
            words=$environ
        fi
    else
        if (( COMP_CWORD == 1 )); then
            words=$( eval "$cmd help |& $sed_cmd" )' help'
        elif [[ $COMP_CWORD == 2 && ${COMP_WORDS[1]} == help ]]; then
            words=$( $cmd help | sed -En '/^The commands are:$/,${ s/^\t([^[:blank:]]+).*/\1/p }' )
        elif [[ $COMP_CWORD == 2 && ${COMP_WORDS[1]} == telemetry ]]; then
            words=$'off\nlocal\non'
        elif [[ $COMP_CWORD == 2 && ${COMP_WORDS[1]} == env ]]; then
            words=$environ
        else
            if [[ ${COMP_WORDS[1]} == tool ]]; then
                if [[ $COMP_CWORD -eq 2 || ($COMP_CWORD -eq 3 && $prev == "-n") ]]; then
                    words=$( $cmd tool | sed -En 's/^([^[:blank:]]+).*/\1/p' )
                else
                    if [[ ${comp_line2% *} =~ [\ ](vet|fix)$ ]]; then
                        words="help"
                    else
                        [[ ${comp_line2% *} == *" vet help" ]] && hcmd2="go tool vet help"
                        [[ ${comp_line2% *} == *" fix help" ]] && hcmd2="go tool fix help"
                        words=$( eval "$hcmd2 |& $sed_cmd" )
                    fi
                fi
            else
                words=$( eval "$hcmd |& $sed_cmd" )
            fi
        fi
    fi
    COMPREPLY=( $(compgen -W "$words" -- "$cur") )
}

complete -o default -o bashdefault -F _go go


