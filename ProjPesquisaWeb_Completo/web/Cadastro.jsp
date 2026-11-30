
<%-- 
    Document   : Cadastro
    Descrição  : Recebe e cadastra as respostas da pesquisa.
--%>

<%@page import="DAO.InserirDAO"%>
<%@page import="model.PesquisaBean"%>
<%@page contentType="text/html" pageEncoding="UTF-8"%>

<!DOCTYPE html>
<html lang="pt-BR">
    <head>
        <meta charset="UTF-8">
        <meta name="viewport" content="width=device-width, initial-scale=1.0">
        <title>Cadastro da Pesquisa</title>
    </head>

    <body>

        <%
            request.setCharacterEncoding("UTF-8");

            try {

                // Buscando os dados do formulário
                String nome = request.getParameter("nome");
                String email = request.getParameter("email");

                int r1 = Integer.parseInt(request.getParameter("r1"));
                int r2 = Integer.parseInt(request.getParameter("r2"));
                int r3 = Integer.parseInt(request.getParameter("r3"));
                int r4 = Integer.parseInt(request.getParameter("r4"));
                int r5 = Integer.parseInt(request.getParameter("r5"));
                int r6 = Integer.parseInt(request.getParameter("r6"));
                int r7 = Integer.parseInt(request.getParameter("r7"));
                int r8 = Integer.parseInt(request.getParameter("r8"));

                // Criando a instância da classe modelo
                PesquisaBean pesq = new PesquisaBean();

                // Encapsulando os dados
                pesq.setNome(nome);
                pesq.setEmail(email);

                pesq.setR1(r1);
                pesq.setR2(r2);
                pesq.setR3(r3);
                pesq.setR4(r4);
                pesq.setR5(r5);
                pesq.setR6(r6);
                pesq.setR7(r7);
                pesq.setR8(r8);

                // Instanciando o DAO
                InserirDAO pesquisa = new InserirDAO();

                // Inserindo os dados no banco
                if (pesquisa.Inserir(pesq)) {
        %>

                    <h2>Pesquisa enviada com sucesso!</h2>
                    <p>Obrigado por compartilhar sua opinião.</p>

        <%
                } else {
        %>

                    <h2>Erro ao cadastrar a pesquisa!</h2>
                    <p>Não foi possível armazenar suas respostas.</p>

        <%
                }

            } catch (NumberFormatException e) {
        %>

                <h2>Dados inválidos!</h2>
                <p>Verifique se todas as perguntas foram respondidas.</p>

        <%
            } catch (Exception e) {
        %>

                <h2>Erro ao processar a pesquisa!</h2>
                <p>Ocorreu um problema durante o cadastro.</p>

        <%
                e.printStackTrace();
            }
        %>

        <a href="index.html">Voltar à página inicial</a>

    </body>
</html>
