# Sagas

A lista dos livros planejados, por saga, com o que fica em cada volume e os termos que valem em todos. Cada volume é escrito numa sessão separada, que não sabe o que a outra decidiu: por isso a sessão do volume lê esta pasta antes de planejar, e a sessão da saga a atualiza por PR com o que os volumes devolvem (skill `sessao-organizar-saga`).

- **Volumes abertos ao mesmo tempo:** no máximo 2, somando as sagas. O gargalo é a revisão do Daniel, e só ele muda esse número.

| Saga | Nome | Volumes |
| --- | --- | --- |
| 1 | [Histórias da Computação](historias-da-computacao.md) | 23 |
| 2 | [Histórias das Linguagens de Programação](historias-das-linguagens-de-programacao.md) | 44 |
| 3 | [Histórias das Plataformas e Frameworks](historias-das-plataformas-e-frameworks.md) | 30 |

## Situações

| Situação | Quer dizer |
| --- | --- |
| Ideia | Está na lista; nada começou |
| Aberto | Tem repositório e sessão do volume; conta no limite |
| Escrito | O Daniel aprovou a versão final |
| Publicado | Está à venda |

## Fronteiras

O que cada volume conta e o que só cita. Assunto que dois volumes disputam ganha uma linha aqui antes de qualquer um dos dois o escrever.

| Assunto | Um volume trata de | O outro trata de |
| --- | --- | --- |
| Nuvem | Saga 1, vol. 22: a ideia de sistema distribuído | Saga 3, vol. 19: os fornecedores e os seus serviços |
| Dados | Saga 1, vol. 17: modelos e bancos de dados | Saga 2, vol. 15: a linguagem SQL |
| Compiladores | Saga 1, vol. 12: como se traduz um programa | Saga 2: cada linguagem só cita o seu |
| Redes e web | Saga 1, vols. 18 e 20: protocolos e internet | Saga 3, vol. 7: o navegador como plataforma |
| Máquinas | Saga 1, vols. 7 e 8: arquitetura e processador | Saga 3, vols. 1 e 4: System/360 e IBM PC |
| Sistemas | Saga 1, vol. 14: como um sistema operacional funciona | Saga 3, vols. 2, 5 e 8: Unix, Windows e Linux |
| Inteligência artificial | Saga 1, vol. 13: a área | Saga 3, vol. 29: o TensorFlow |
| Interface | Saga 1, vols. 15 e 16: gráficos e interação | Saga 3, vols. 3 e 16: MVC e Unity |
| Java | Saga 2, vol. 29: a linguagem | Saga 3, vol. 10: a plataforma |
| C# e .NET | Saga 2, vol. 33: a linguagem | Saga 3, vol. 12: a plataforma |
| Roslyn | Saga 2, vol. 33: o compilador por dentro | Saga 3, vol. 12: só como marco da abertura do .NET |
| CLR e DLR | Saga 3, vol. 12: como funcionam | Saga 2, vol. 33: só remissão |

## Termos

Os termos que aparecem em mais de um volume. O glossário de cada livro segue esta tabela e acrescenta os que são só dele. "A decidir" marca o termo que dois livros já traduzem de jeitos diferentes: quem decide é o Daniel.

| Termo | Tradução ou grafia | Evitar |
| --- | --- | --- |
| SDK (*software development kit*) | kit de desenvolvimento de software | |
| DLR (*Dynamic Language Runtime*) | ambiente de execução de linguagens dinâmicas | |
| Ecma (*Ecma International*) | "Ecma" para a organização; "ECMA" só no número do padrão, como ECMA-334 | ECMA para a organização |
| CLR (*Common Language Runtime*) | A decidir: "ambiente de execução comum de linguagens" (C#) ou "ambiente comum de execução de linguagens" (.NET) | |
| COM (*Component Object Model*) | A decidir: "modelo de objetos de componentes" (C#) ou "modelo de objetos componentes" (.NET) | |
