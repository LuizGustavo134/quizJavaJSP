
(function () {
    const form = document.getElementById("quiz-form");
    const perguntas = Array.from(form.querySelectorAll(".question-step"));

    const respostasCorretas = ["2", "2", "3", "1", "2", "1", "1", "2"];

    const botaoAnterior = document.getElementById("previous-question");
    const botaoProxima = document.getElementById("next-question");
    const botaoRefazer = document.getElementById("restart-quiz");

    const feedback = document.getElementById("quiz-feedback");
    const resultado = document.getElementById("quiz-result");

    const numeroPergunta = document.getElementById("question-number");
    const textoProgresso = document.getElementById("progress-text");
    const barraProgresso = document.getElementById("progress-fill");

    const progresso = form.querySelector(".quiz-progress");
    const listaPerguntas = form.querySelector(".question-list");

    const titulo = form.closest(".quiz-card").querySelector(".card-header h1");
    const tituloOriginal = titulo.textContent;

    const linksRodape = form.querySelectorAll(".card-footer > a");

    let perguntaAtual = 0;
    let quizFinalizado = false;

    function obterResposta(indice) {
        return perguntas[indice].querySelector('input[type="radio"]:checked');
    }

    function contarAcertos() {
        let acertos = 0;

        perguntas.forEach(function (pergunta, indice) {
            const resposta = obterResposta(indice);

            if (resposta && resposta.value === respostasCorretas[indice]) {
                acertos++;
            }
        });

        return acertos;
    }

    function mostrarFeedback() {
        const resposta = obterResposta(perguntaAtual);

        feedback.className = "quiz-feedback";

        if (!resposta) {
            feedback.textContent = "";
            return;
        }

        if (resposta.value === respostasCorretas[perguntaAtual]) {
            feedback.textContent = "Correto!";
            feedback.classList.add("is-correct");
        } else {
            feedback.textContent = "Incorreto.";
            feedback.classList.add("is-incorrect");
        }
    }

    function mostrarResultado() {
        quizFinalizado = true;

        const acertos = contarAcertos();
        const erros = perguntas.length - acertos;

        resultado.textContent =
            "Você acertou " + acertos +
            " de " + perguntas.length +
            " perguntas e errou " + erros + ".";

        resultado.hidden = false;
        listaPerguntas.hidden = true;
        progresso.hidden = true;
        feedback.hidden = true;
        numeroPergunta.hidden = true;

        botaoAnterior.hidden = true;
        botaoProxima.hidden = true;
        botaoRefazer.hidden = false;

        titulo.textContent = "Resultado do Quiz";

        linksRodape.forEach(function (link) {
            link.hidden = true;
        });
    }

    function mostrarPergunta(indice) {
        perguntaAtual = indice;

        perguntas.forEach(function (pergunta, posicao) {
            pergunta.classList.toggle("ativa", posicao === perguntaAtual);
        });

        numeroPergunta.textContent =
            String(perguntaAtual + 1).padStart(2, "0");

        textoProgresso.textContent =
            "Pergunta " + (perguntaAtual + 1) +
            " de " + perguntas.length;

        barraProgresso.style.width =
            ((perguntaAtual + 1) / perguntas.length * 100) + "%";

        botaoAnterior.hidden = perguntaAtual === 0;
        botaoProxima.hidden = perguntaAtual === perguntas.length - 1;

        mostrarFeedback();
    }

    perguntas.forEach(function (pergunta, indice) {
        pergunta.addEventListener("change", function () {
            if (quizFinalizado || indice !== perguntaAtual) {
                return;
            }

            mostrarFeedback();

            if (perguntaAtual === perguntas.length - 1) {
                pergunta.querySelectorAll('input[type="radio"]').forEach(function (opcao) {
                    opcao.disabled = true;
                });

                mostrarResultado();
            }
        });
    });

    botaoProxima.addEventListener("click", function () {
        if (!obterResposta(perguntaAtual)) {
            feedback.textContent = "Selecione uma resposta para continuar.";
            feedback.className = "quiz-feedback is-incorrect";
            return;
        }

        mostrarPergunta(perguntaAtual + 1);
    });

    botaoAnterior.addEventListener("click", function () {
        mostrarPergunta(perguntaAtual - 1);
    });

    botaoRefazer.addEventListener("click", function () {
        form.reset();

        perguntas.forEach(function (pergunta) {
            pergunta.querySelectorAll('input[type="radio"]').forEach(function (opcao) {
                opcao.disabled = false;
            });
        });

        quizFinalizado = false;

        resultado.hidden = true;
        feedback.hidden = false;
        listaPerguntas.hidden = false;
        progresso.hidden = false;
        numeroPergunta.hidden = false;

        botaoRefazer.hidden = true;

        titulo.textContent = tituloOriginal;

        linksRodape.forEach(function (link) {
            link.hidden = false;
        });

        mostrarPergunta(0);
    });

    form.addEventListener("submit", function (event) {
        event.preventDefault();
    });

    mostrarPergunta(0);

}());
