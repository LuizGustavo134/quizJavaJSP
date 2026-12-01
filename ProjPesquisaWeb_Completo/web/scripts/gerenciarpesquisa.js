document.addEventListener("submit", function (event) {
    const form = event.target;
    const confirmacao = form.getAttribute("data-confirm");

    if (confirmacao && !window.confirm(confirmacao)) {
        event.preventDefault();
    }
});
