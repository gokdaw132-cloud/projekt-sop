#!/bin/bash

player_symbol="O"
computer_symbol="X"
next_move="p"

player_moves=0
computer_moves=0
moves_total=0

board=()

show_help() {
    echo "Gra w kółko i krzyżyk"
    echo
    echo "Użycie:"
    echo "  ./kolko_krzyzyk.sh [opcje]"
    echo
    echo "Opcje:"
    echo "  -h                  Wyświetla pomoc"
    echo "  -f                  Gracz zaczyna jako pierwszy"
    echo "  -s                  Komputer zaczyna jako pierwszy"
    echo "  -p SYMBOL           Symbol gracza: X albo O"
    echo "  -x ZNAK             Zmienia wygląd symbolu X na dowolny znak"
    echo "  -o ZNAK             Zmienia wygląd symbolu O na dowolny znak"
    echo
    echo "Przykłady:"
    echo "  ./kolko_krzyzyk.sh"
    echo "  ./kolko_krzyzyk.sh -s"
    echo "  ./kolko_krzyzyk.sh -p X"
    echo "  ./kolko_krzyzyk.sh -p X -s"
    echo "  ./kolko_krzyzyk.sh -x A -o B"
    echo
}

display_x="X"
display_o="O"


while [[ $# -gt 0 ]]; do
    case "$1" in
        -h)
            show_help
            exit 0
            ;;
        -f)
            next_move="p"
            shift 1
            ;;
        -s)
            next_move="b"
            shift 1
            ;;
        -p)
            if [[ -z "$2" ]]; then
                echo "Błąd: parametr -p wymaga wartości X albo O."
                exit 1
            fi

            if [[ "$2" == "X" || "$2" == "x" ]]; then
                player_symbol="X"
                computer_symbol="O"
            elif [[ "$2" == "O" || "$2" == "o" ]]; then
                player_symbol="O"
                computer_symbol="X"
            else
                echo "Błąd: symbol gracza musi być X albo O."
                exit 1
            fi

            shift 2
            ;;
        -x)
            if [[ -z "$2" ]]; then
                echo "Błąd: parametr -x wymaga znaku."
                exit 1
            fi

            display_x="$2"
            shift 2
            ;;
        -o)
            if [[ -z "$2" ]]; then
                echo "Błąd: parametr -o wymaga znaku."
                exit 1
            fi

            display_o="$2"
            shift 2
            ;;
        *)
            echo "Nieznany parametr: $1"
            echo "Użyj -h, aby zobaczyć pomoc."
            exit 1
            ;;
    esac
done

get_display_symbol() {
    symbol="$1"

    if [[ "$symbol" == "X" ]]; then
        echo "$display_x"
    elif [[ "$symbol" == "O" ]]; then
        echo "$display_o"
    else
        echo " "
    fi
}

draw_board() {
    clear
    echo "====================="
    echo "  KÓŁKO I KRZYŻYK"
    echo "====================="
    echo

    echo "Gracz:     $(get_display_symbol "$player_symbol")"
    echo "Komputer: $(get_display_symbol "$computer_symbol")"
    echo

    echo "     1   2   3"
    echo
    echo "1    $(get_display_symbol "${board[0]}") | $(get_display_symbol "${board[1]}") | $(get_display_symbol "${board[2]}")"
    echo "    ---+---+---"
    echo "2    $(get_display_symbol "${board[3]}") | $(get_display_symbol "${board[4]}") | $(get_display_symbol "${board[5]}")"
    echo "    ---+---+---"
    echo "3    $(get_display_symbol "${board[6]}") | $(get_display_symbol "${board[7]}") | $(get_display_symbol "${board[8]}")"
    echo
}

is_free() {
    [[ -z "${board["$1"]}" ]]
}

make_player_move() {
    while true; do
        echo "Podaj koordynaty ruchu."
        read -p "Wiersz [1-3]: " row
        read -p "Kolumna [1-3]: " col

        if ! [[ "$row" =~ ^[1-3]$ && "$col" =~ ^[1-3]$ ]]; then
            echo "Błąd: podaj liczby od 1 do 3."
            echo
            continue
        fi

        index=$(( ($row - 1) * 3 + ($col - 1) ))

        if is_free "$index"; then
            board[$index]="$player_symbol"
            player_moves=$(( $player_moves + 1 ))
            moves_total=$(( $moves_total + 1 ))
            break
        else
            echo "To pole jest już zajęte."
            echo
        fi
    done

    next_move="b"
}

make_computer_move() {
    free_fields=()

    for i in {0..8}; do
        if is_free "$i"; then
            free_fields+=("$i")
        fi
    done

    if [[ ${#free_fields[@]} -eq 0 ]]; then
        return
    fi

    random_index=$(( $RANDOM % ${#free_fields[@]} ))
    chosen_field="${free_fields[$random_index]}"

    board[$chosen_field]="$computer_symbol"
    computer_moves=$(( $computer_moves + 1 ))
    moves_total=$(( $moves_total + 1 ))

    next_move="p"
}

check_winner() {
    symbol="$1"

    winning_lines=(
        "0 1 2"
        "3 4 5"
        "6 7 8"
        "0 3 6"
        "1 4 7"
        "2 5 8"
        "0 4 8"
        "2 4 6"
    )

    for line in "${winning_lines[@]}"; do
        set $line

        if [[ "${board[$1]}" == "$symbol" && "${board[$2]}" == "$symbol" && "${board[$3]}" == "$symbol" ]]; then
            return 0
        fi
    done

    return 1
}

is_draw() {
    [[ "$moves_total" -eq 9 ]]
}

show_result() {
    echo "====================="
    echo "KONIEC GRY"
    echo "====================="
    echo
    echo "Ruchy gracza:    $player_moves"
    echo "Ruchy komputera: $computer_moves"
    echo

    if check_winner "$player_symbol"; then
        echo "Wygrał gracz!"
    elif check_winner "$computer_symbol"; then
        echo "Wygrał komputer!"
    else
        echo "Remis!"
    fi
}

while true; do
    draw_board

    if [[ "$next_move" == "p" ]]; then
        make_player_move

        if check_winner "$player_symbol" || is_draw; then
            draw_board
            break
        fi
    else
        echo "Ruch komputera..."
        sleep 1
        make_computer_move

        if check_winner "$computer_symbol" || is_draw; then
            draw_board
            break
        fi
    fi
done

show_result
