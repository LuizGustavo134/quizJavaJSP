<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="java.sql.Connection"%>
<%@page import="java.sql.PreparedStatement"%>
<%@page import="java.sql.ResultSet"%>
<%@page import="java.sql.SQLException"%>
<%@page import="java.util.ArrayList"%>
<%@page import="java.util.List"%>
<%@page import="java.util.Locale"%>
<%@page import="util.ConectaBD"%>
<%!
    private String escaparHtml(String valor) {
        if (valor == null) {
            return "—";
        }

        return valor.replace("&", "&amp;")
                .replace("<", "&lt;")
                .replace(">", "&gt;")
                .replace("\"", "&quot;")
                .replace("'", "&#39;");
    }
%>
<%
    String[] perguntas = {
        "Experiência geral no site",
        "Seção ou recurso de maior interesse",
        "Novidade das informações",
        "Facilidade para encontrar informações",
        "Aparência e organização visual",
        "Clareza e interesse do conteúdo",
        "Recomendação do site",
        "Intenção de retornar ao site"
    };
    List<String[]> participantes = new ArrayList<String[]>();
    List<List<String[]>> distribuicao = new ArrayList<List<String[]>>();
    int[] totaisPorPergunta = new int[perguntas.length];
    String erroCarregamento = null;

    for (int i = 0; i < perguntas.length; i++) {
        distribuicao.add(new ArrayList<String[]>());
    }

    String sqlParticipantes =
            "SELECT usuario.nome, pesquisa.r1, pesquisa.r2, pesquisa.r3, "
            + "pesquisa.r4, pesquisa.r5, pesquisa.r6, pesquisa.r7, pesquisa.r8 "
            + "FROM usuario INNER JOIN pesquisa "
            + "ON usuario.id = pesquisa.id_usuario "
            + "ORDER BY usuario.id DESC";
    String sqlDistribuicao =
            "SELECT respostas.pergunta, respostas.resposta, COUNT(*) AS quantidade "
            + "FROM ("
            + "SELECT 1 AS pergunta, r1 AS resposta FROM pesquisa "
            + "UNION ALL SELECT 2, r2 FROM pesquisa "
            + "UNION ALL SELECT 3, r3 FROM pesquisa "
            + "UNION ALL SELECT 4, r4 FROM pesquisa "
            + "UNION ALL SELECT 5, r5 FROM pesquisa "
            + "UNION ALL SELECT 6, r6 FROM pesquisa "
            + "UNION ALL SELECT 7, r7 FROM pesquisa "
            + "UNION ALL SELECT 8, r8 FROM pesquisa"
            + ") AS respostas "
            + "WHERE respostas.resposta IS NOT NULL "
            + "AND TRIM(respostas.resposta) <> '' "
            + "GROUP BY respostas.pergunta, respostas.resposta "
            + "ORDER BY respostas.pergunta, respostas.resposta";

    try (Connection conexao = ConectaBD.conectar();
            PreparedStatement consultaParticipantes =
                    conexao.prepareStatement(sqlParticipantes);
            ResultSet resultadoParticipantes =
                    consultaParticipantes.executeQuery()) {

        while (resultadoParticipantes.next()) {
            String[] participante = new String[perguntas.length + 1];
            participante[0] = resultadoParticipantes.getString("nome");
            for (int i = 1; i < participante.length; i++) {
                participante[i] = resultadoParticipantes.getString("r" + i);
            }
            participantes.add(participante);
        }

        try (PreparedStatement consultaDistribuicao =
                conexao.prepareStatement(sqlDistribuicao);
                ResultSet resultadoDistribuicao =
                        consultaDistribuicao.executeQuery()) {
            while (resultadoDistribuicao.next()) {
                int indicePergunta = resultadoDistribuicao.getInt("pergunta") - 1;
                String resposta = resultadoDistribuicao.getString("resposta");
                int quantidade = resultadoDistribuicao.getInt("quantidade");

                distribuicao.get(indicePergunta).add(
                        new String[]{resposta, Integer.toString(quantidade)});
                totaisPorPergunta[indicePergunta] += quantidade;
            }
        }
    } catch (ClassNotFoundException | SQLException e) {
        application.log("Não foi possível carregar o relatório da pesquisa.", e);
        response.setStatus(500);
        erroCarregamento = "Não foi possível carregar os dados da pesquisa. "
                + "Verifique a conexão com o banco de dados e tente novamente.";
    }
%>
<!DOCTYPE html>
<html lang="pt-BR">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <meta name="description" content="Respostas e resultados da pesquisa de satisfação.">
    <title>Relatório da pesquisa</title>
    <link rel="stylesheet" href="Style/relatorio.css">
</head>
<body class="report-page">
    <main class="report-container">
        <header class="report-header">
            <div>
                <p class="eyebrow">Pesquisa de satisfação</p>
                <h1>Relatório de respostas</h1>
                <p class="report-description">
                    Confira as respostas enviadas e a distribuição percentual por pergunta.
                </p>
            </div>
            <nav class="report-actions" aria-label="Navegação do relatório">
                <a class="back-link" href="index.html">Voltar ao início</a>
                <a class="back-link" href="EditarPesquisa.jsp">Editar</a>
            </nav>
        </header>

        <% if (erroCarregamento != null) { %>
            <section class="notice notice-error" role="alert">
                <h2>Erro ao consultar a pesquisa</h2>
                <p><%= escaparHtml(erroCarregamento) %></p>
            </section>
        <% } else { %>
            <section class="summary-card" aria-labelledby="summary-title">
                <div class="section-heading">
                    <div>
                        <p class="eyebrow">Visão geral</p>
                        <h2 id="summary-title">Percentual por alternativa</h2>
                    </div>
                    <p class="response-count">
                        <strong><%= participantes.size() %></strong>
                        <span><%= participantes.size() == 1 ? "participante" : "participantes" %></span>
                    </p>
                </div>

                <% for (int i = 0; i < perguntas.length; i++) { %>
                    <article class="question-summary">
                        <h3><span class="question-number"><%= i + 1 %></span><%= escaparHtml(perguntas[i]) %></h3>
                        <% if (distribuicao.get(i).isEmpty()) { %>
                            <p class="empty-message">Ainda não há respostas para esta pergunta.</p>
                        <% } else { %>
                            <ul class="answer-results">
                                <% for (String[] alternativa : distribuicao.get(i)) {
                                    int quantidade = Integer.parseInt(alternativa[1]);
                                    double percentual = totaisPorPergunta[i] == 0
                                            ? 0
                                            : quantidade * 100.0 / totaisPorPergunta[i];
                                    String percentualBarra =
                                            String.format(Locale.US, "%.1f", percentual);
                                    String percentualTexto =
                                            String.format(new Locale("pt", "BR"), "%.1f", percentual);
                                %>
                                    <li class="answer-result">
                                        <div class="answer-label">
                                            <span><%= escaparHtml(alternativa[0]) %></span>
                                            <strong><%= percentualTexto %>%</strong>
                                        </div>
                                        <div class="answer-bar-row">
                                            <progress value="<%= percentualBarra %>" max="100"
                                                    aria-label="<%= escaparHtml(alternativa[0]) %>: <%= percentualTexto %>%"></progress>
                                            <span class="answer-count"><%= quantidade %>
                                                <%= quantidade == 1 ? "resposta" : "respostas" %></span>
                                        </div>
                                    </li>
                                <% } %>
                            </ul>
                        <% } %>
                    </article>
                <% } %>
            </section>

            <section class="responses-card" aria-labelledby="responses-title">
                <div class="section-heading">
                    <div>
                        <p class="eyebrow">Respostas individuais</p>
                        <h2 id="responses-title">Participantes e respostas</h2>
                    </div>
                </div>

                <% if (participantes.isEmpty()) { %>
                    <p class="empty-message">Nenhuma resposta foi cadastrada ainda.</p>
                <% } else { %>
                    <div class="table-scroll">
                        <table>
                            <caption>Nome dos participantes e respostas às oito perguntas.</caption>
                            <thead>
                                <tr>
                                    <th scope="col">Nome</th>
                                    <% for (int i = 0; i < perguntas.length; i++) { %>
                                        <th scope="col">Pergunta <%= i + 1 %></th>
                                    <% } %>
                                </tr>
                            </thead>
                            <tbody>
                                <% for (String[] participante : participantes) { %>
                                    <tr>
                                        <th scope="row"><%= escaparHtml(participante[0]) %></th>
                                        <% for (int i = 1; i < participante.length; i++) { %>
                                            <td><%= escaparHtml(participante[i]) %></td>
                                        <% } %>
                                    </tr>
                                <% } %>
                            </tbody>
                        </table>
                    </div>
                <% } %>
            </section>
        <% } %>
    </main>
</body>
</html>
