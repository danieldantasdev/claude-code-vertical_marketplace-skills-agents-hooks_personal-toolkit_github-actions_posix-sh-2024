#!/bin/sh
# Os prefixos que o Quarto reserva para referência cruzada: figura, tabela, listagem, equação, seção, blocos de teorema,
# demonstração e avisos. A referência pode vir com a primeira letra maiúscula (@Def-a). Lido com ".", não se executa.
# shellcheck disable=SC2034 # usado por quem lê este arquivo
prefixos_do_quarto='fig|tbl|lst|eq|sec|thm|lem|cor|prp|cnj|def|exm|exr|sol|rem|alg|prf|nte|tip|wrn|imp|cau'
