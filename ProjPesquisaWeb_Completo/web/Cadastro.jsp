<%-- 
    Document   : Cadastro
    Descrição  : Recebe e cadastra as respostas da pesquisa.
--%>

<%@page import="DAO.InserirDAO"%>
<%@page import="model.Entrevistado"%>
<%@page contentType="text/html" pageEncoding="UTF-8"%>


<%
    request.setCharacterEncoding("UTF-8");

    boolean sucesso = false;
    String mensagem = "";

    try {

        // 1. Recebendo o nome
        String nome = request.getParameter("nome");

        if (nome == null || nome.trim().isEmpty()) {
            throw new IllegalArgumentException("Informe seu nome.");
        }

        // 2. Recebendo as oito respostas como texto
        String[] respostas = new String[8];

        for (int i = 0; i < respostas.length; i++) {

            String valor = request.getParameter("r" + (i + 1));

            if (valor == null || valor.trim().isEmpty()) {
                throw new IllegalArgumentException(
                    "Todas as perguntas precisam ser respondidas."
                );
            }

            respostas[i] = valor;
        }

        // 3. Criando o objeto Entrevistado
        Entrevistado ent = new Entrevistado();

        ent.setNome(nome.trim());

        ent.setR1(respostas[0]);
        ent.setR2(respostas[1]);
        ent.setR3(respostas[2]);
        ent.setR4(respostas[3]);
        ent.setR5(respostas[4]);
        ent.setR6(respostas[5]);
        ent.setR7(respostas[6]);
        ent.setR8(respostas[7]);

        // 4. Instanciando o DAO
        InserirDAO pesquisa = new InserirDAO();

        // 5. Inserindo no banco de dados
        sucesso = pesquisa.Inserir(ent);

        if (sucesso) {
            mensagem = "Obrigado por compartilhar sua opinião.";
        } else {
            mensagem = "Não foi possível armazenar suas respostas.";
        }

    } catch (IllegalArgumentException e) {

        mensagem = e.getMessage();

    } catch (Exception e) {

        application.log("Erro ao cadastrar a pesquisa.", e);

        mensagem = "Ocorreu um problema durante o cadastro.";
    }
%>


<!DOCTYPE html>
<html lang="pt-BR">

<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">

    <title>Resultado da Pesquisa</title>

    <link rel="stylesheet" href="Style/feedback.css">
</head>

<body class="feedback-page">

    <main class="main-container">

        <section class="quiz-card">

            <header class="card-header">
                <h1>Pesquisa de satisfação</h1>
            </header>

            <div style="padding: 25px 20px; text-align: center;">

                <% if (sucesso) { %>

                    <h2>Pesquisa enviada com sucesso!</h2>

                    <p>
                        <%= mensagem %>
                    </p>

                <% } else { %>

                    <h2>Erro ao enviar a pesquisa!</h2>

                    <p>
                        <%= mensagem %>
                    </p>

                <% } %>

            </div>

            <footer class="card-footer">

                <a href="index.html">Voltar ao início</a>

                <% if (!sucesso) { %>

                    <div class="card-actions">
                        <button type="button"
                                onclick="window.location.href='feedback.html'">
                            Tentar novamente
                        </button>
                    </div>

                <% } %>

            </footer>

        </section>

    </main>

</body>
</html>