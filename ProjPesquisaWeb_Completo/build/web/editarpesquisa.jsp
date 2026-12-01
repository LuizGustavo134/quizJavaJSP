<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="DAO.EditarDAO"%>
<%@page import="DAO.ExcluirDAO"%>
<%@page import="java.sql.Connection"%>
<%@page import="java.sql.PreparedStatement"%>
<%@page import="java.sql.ResultSet"%>
<%@page import="java.sql.SQLException"%>
<%@page import="java.util.ArrayList"%>
<%@page import="java.util.List"%>
<%@page import="util.ConectaBD"%>
<%!
    private String escaparHtml(String valor) {
        if (valor == null) {
            return "-";
        }

        return valor.replace("&", "&amp;")
                .replace("<", "&lt;")
                .replace(">", "&gt;")
                .replace("\"", "&quot;")
                .replace("'", "&#39;");
    }

    private int obterIdPositivo(String valor) {
        try {
            int id = Integer.parseInt(valor);
            if (id > 0) {
                return id;
            }
        } catch (NumberFormatException e) {
            throw new IllegalArgumentException("Selecione um registro válido.");
        }
        throw new IllegalArgumentException("Selecione um registro válido.");
    }
%>
<%
    request.setCharacterEncoding("UTF-8");
    String erro = null;
    String mensagem = null;

    if ("POST".equalsIgnoreCase(request.getMethod())) {
        try {
            String acao = request.getParameter("acao");

            if ("alterar-nome".equals(acao)) {
                int idUsuario = obterIdPositivo(request.getParameter("idUsuario"));
                String nome = request.getParameter("nome");
                if (nome == null || nome.trim().isEmpty()) {
                    throw new IllegalArgumentException("Informe o nome do usuário.");
                }
                nome = nome.trim();
                if (nome.length() > 100) {
                    throw new IllegalArgumentException(
                            "O nome deve ter no máximo 100 caracteres.");
                }

               if (new EditarDAO().EditarNome(idUsuario, nome)) {
                response.sendRedirect("EditarPesquisa.jsp?status=nome-atualizado");
                return;
            }
                erro = "O usuário não foi encontrado. Atualize a página e tente novamente.";
            } else if ("excluir".equals(acao)) {
                int idPesquisa = obterIdPositivo(request.getParameter("idPesquisa"));
                if (new ExcluirDAO().ExcluirPesquisa(idPesquisa)) {
                    response.sendRedirect("EditarPesquisa.jsp?status=pesquisa-excluida");
                    return;
                }
                erro = "A pesquisa não foi encontrada. Atualize a página e tente novamente.";
            } else {
                response.setStatus(400);
                erro = "Ação inválida.";
            }
        } catch (IllegalArgumentException e) {
            response.setStatus(400);
            erro = e.getMessage();
        } catch (ClassNotFoundException | SQLException e) {
            application.log("Erro ao alterar ou excluir uma pesquisa.", e);
            response.setStatus(500);
            erro = "Não foi possível concluir a operação. Tente novamente mais tarde.";
        }
    } else {
        String status = request.getParameter("status");
        if ("nome-atualizado".equals(status)) {
            mensagem = "Nome atualizado com sucesso.";
        } else if ("pesquisa-excluida".equals(status)) {
            mensagem = "Pesquisa excluída com sucesso.";
        }
    }

    List<String[]> pesquisas = new ArrayList<String[]>();
    String sql =
            "SELECT usuario.id AS id_usuario, pesquisa.id_pesquisa, usuario.nome "
            + "FROM usuario INNER JOIN pesquisa "
            + "ON usuario.id = pesquisa.id_usuario "
            + "ORDER BY pesquisa.id_pesquisa DESC";

    try (Connection conexao = ConectaBD.conectar();
            PreparedStatement consulta = conexao.prepareStatement(sql);
            ResultSet resultado = consulta.executeQuery()) {
        while (resultado.next()) {
            pesquisas.add(new String[]{
                Integer.toString(resultado.getInt("id_usuario")),
                Integer.toString(resultado.getInt("id_pesquisa")),
                resultado.getString("nome")
            });
        }
    } catch (ClassNotFoundException | SQLException e) {
        application.log("Erro ao carregar as pesquisas para gerenciamento.", e);
        response.setStatus(500);
        erro = "Não foi possível carregar as pesquisas. Verifique a conexão com o banco.";
    }
%>
<!DOCTYPE html>
<html lang="pt-BR">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <meta name="description" content="Gerencie o nome dos participantes e suas pesquisas.">
    <title>Gerenciar pesquisas</title>
    <link rel="stylesheet" href="Style/EditarPesquisa.css">
</head>
<body class="manage-page">
    <main class="manage-container">
        <header class="manage-header">
            <div>
                <p class="eyebrow">Pesquisa de satisfação</p>
                <h1>Gerenciar pesquisas</h1>
                <p>Corrija o nome do participante ou exclua uma pesquisa.</p>
            </div>
            <a class="back-link" href="relatorio.jsp">Voltar ao relatório</a>
        </header>

        <section class="manage-card" aria-labelledby="participants-title">
            <h2 id="participants-title">Participantes cadastrados</h2>
            <p class="manage-notice">
                As respostas não podem ser alteradas. Nesta página, somente o nome pode ser
                atualizado.
            </p>

            <% if (mensagem != null) { %>
                <p class="feedback-message success" role="status"><%= escaparHtml(mensagem) %></p>
            <% } %>
            <% if (erro != null) { %>
                <p class="feedback-message error" role="alert"><%= escaparHtml(erro) %></p>
            <% } %>

            <% if (pesquisas.isEmpty()) { %>
                <p class="empty-message">Nenhuma pesquisa cadastrada.</p>
            <% } else { %>
                <div class="table-scroll">
                    <table>
                        <caption>Altere o nome ou exclua a pesquisa correspondente.</caption>
                        <thead>
                            <tr>
                                <th scope="col">Pesquisa</th>
                                <th scope="col">Nome do participante</th>
                                <th scope="col">Ações</th>
                            </tr>
                        </thead>
                        <tbody>
                            <% for (String[] pesquisa : pesquisas) {
                                String campoNome = "nome-" + pesquisa[1];
                            %>
                                <tr>
                                    <th scope="row">#<%= escaparHtml(pesquisa[1]) %></th>
                                    <td>
                                        <form class="name-form" method="post"
                                              action="EditarPesquisa.jsp">
                                            <input type="hidden" name="acao" value="alterar-nome">
                                            <input type="hidden" name="idUsuario"
                                                    value="<%= escaparHtml(pesquisa[0]) %>">
                                            <label class="visually-hidden" for="<%= campoNome %>">
                                                Nome do participante da pesquisa
                                                <%= escaparHtml(pesquisa[1]) %>
                                            </label>
                                            <input id="<%= campoNome %>" type="text" name="nome"
                                                    value="<%= escaparHtml(pesquisa[2]) %>"
                                                    maxlength="100" required>
                                            <button type="submit">Salvar nome</button>
                                        </form>
                                    </td>
                                    <td>
                                        <form method="post" action="EditarPesquisa.jsp"
                                                data-confirm="Excluir esta pesquisa? Essa ação não pode ser desfeita.">
                                            <input type="hidden" name="acao" value="excluir">
                                            <input type="hidden" name="idPesquisa"
                                                    value="<%= escaparHtml(pesquisa[1]) %>">
                                            <button class="delete-button" type="submit">
                                                Excluir pesquisa
                                            </button>
                                        </form>
                                    </td>
                                </tr>
                            <% } %>
                        </tbody>
                    </table>
                </div>
            <% } %>
        </section>

        <footer class="manage-footer">
            <a href="feedback.html">Ir para a pesquisa de satisfação</a>
        </footer>
    </main>
    <script src="scripts/gerenciarpesquisa.js" defer></script>
</body>
</html>
