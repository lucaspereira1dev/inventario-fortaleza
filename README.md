🏰 The Workmaze: Protocolo de Automação PL/SQL

    "Um labirinto de túneis, burocracia e triggers que disparam mais rápido que um virote de besta. Aqui, a lógica é lei e o ROLLBACK é a única salvação."

📜 Sobre o Projeto (Lore)

A fortaleza de The Workmaze é conhecida por duas coisas: seus corredores infinitos e sua gestão ineficiente de recursos. Os escribas antigos apenas anotavam dados em tabelas estáticas (INSERT/SELECT), o que resultou na "Grande Crise da Cerveja de 1250".

Para evitar novos colapsos sociais (e Tantrum Spirals), a equipe de engenharia desenvolveu uma camada de inteligência procedural (PL/SQL). Agora, o banco de dados reage sozinho a mortes, roubos de ferramentas e mineração ilegal de Adamantina.
🎯 Objetivos da Missão (Requisitos Técnicos)

Este projeto evolui um esquema simples para um sistema robusto de regras de negócio automatizadas, atendendo às demandas dos Supervisores:

    [x] Funções Diversificadas (6 Total):

        Retornos variados: Simples (Int), Complexo (Record), Tabela, Booleano e Void.

        Uso de Lógica Aninhada (Função chamando Função).

    [x] Relatórios Estratégicos (5 Views): Visões para monitorar produtividade, ferramentas quebradas e demografia.

    [x] Sistema de Gatilhos (Triggers Completas):

        Cobertura total: INSERT, UPDATE, DELETE.

        Tempos variados: BEFORE, AFTER, INSTEAD OF.

    [x] Controle de Fluxo e Exceções:

        Uso de IF-THEN-ELSE para validações críticas.

        RAISE EXCEPTION para impedir milagres (conserto mágico de ferramentas) ou mineração perigosa.

    [x] Estruturas de Repetição (Bônus): Uso de LOOP/FOR para simular desastres em massa (Terremotos).


💎 Automação e Lógica (Snippets)
    1. O Simulador de Desastres (Loop & Void Function)

    "Quando a terra treme, nada fica inteiro. Uma função que percorre todas as ferramentas de um clã específico e reduz sua durabilidade em massa."

    ``` 
        CREATE OR REPLACE FUNCTION simular_terremoto(id_cla_afetado INT) RETURNS VOID AS $$
        BEGIN
        FOR ferramenta_rec IN SELECT ... LOOP
            UPDATE ferramentas SET durabilidade = ...
        END LOOP;
        END;
        $$
    ```

    2. A Auditoria de Sobriedade (Nested Functions & Exceptions)

    "Um anão sóbrio é um anão infeliz. Esta função chama uma função auxiliar (calcular_demanda_cerveja) e levanta uma exceção se o estoque estiver baixo."

    ```
        IF estoque_atual < estoque_necessario THEN
        RAISE EXCEPTION 'ALERTA: O Clã % precisa de mais cerveja!', id_cla;
        END IF;
    ```
    
    3. Proteção contra Ganância (Trigger Before Insert)

    "Nem todos podem tocar na pedra sagrada. Impede que anões inexperientes tentem minerar a lendária Adamantina."
  
    ```
        IF NEW.minerio = 'Adamantina' AND skill_anao < 10 THEN
        RAISE EXCEPTION 'Perigo! Apenas Mestres podem minerar Adamantina.';
        END IF;
    ```

    4. O Obituário Automático (Trigger After Delete)

    "Ninguém é esquecido em The Workmaze. Ao deletar um anão da tabela principal, o sistema automaticamente gera um registro na tabela de logs históricos."

    ``` ```

🚀 Como Executar

    1.Acesse a Forja: Utilize o SQLiteOnline (Selecione PostgreSQL) ou seu PGAdmin local (Versão 14+).

    2.Carregue o Script: Copie o conteúdo do arquivo script_completo.sql.

    3.Execute: Rode o script inteiro de uma vez para criar as tabelas, povoar os dados e compilar as funções/triggers.

    4.Teste a Lógica:

    ```
    -- Tentar consertar uma ferramenta magicamente (Isso vai falhar!)
    UPDATE ferramentas SET durabilidade = 100 WHERE id = 3;

    -- Simular um terremoto no Clã 1
    SELECT simular_terremoto(1);
    ```

⚠️ Avisos da Administração da Fortaleza

    Cuidado com Gatos: Não deixe gatos entrarem na taverna; eles podem sofrer envenenamento por álcool se pisarem em poças de cerveja (bug clássico corrigido na v14).

    Recursividade: Cuidado ao criar funções que chamam a si mesmas; você pode acabar cavando um buraco até o inferno (Stack Overflow).

    Magma: Não há triggers para proteger seus dados contra inundações de magma. Faça backups.