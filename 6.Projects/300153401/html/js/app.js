let tickets = JSON.parse(localStorage.getItem("tickets") || JSON.stringify([{title:"Connexion Internet indisponible",category:"Réseau",priority:"Urgente",resolved:false},{title:"Imprimante non détectée",category:"Matériel",priority:"Haute",resolved:false},{title:"Erreur de mise à jour Windows",category:"Logiciel",priority:"Normale",resolved:false}]));

function render() {
    const container = document.getElementById("tickets");
    container.replaceChildren();

    document.getElementById("total").textContent = tickets.length;
    document.getElementById("pending").textContent =
        tickets.filter(t => !t.resolved).length;
    document.getElementById("resolved").textContent =
        tickets.filter(t => t.resolved).length;

    tickets.forEach((ticket, i) => {
        const div = document.createElement("div");
        div.className = "ticket";

        const title = document.createElement("h3");
        title.textContent = ticket.title;

        const info = document.createElement("p");
        info.textContent = ticket.category + " | " +
            ticket.priority + " | " +
            (ticket.resolved ? "Resolu" : "En cours");

        const resolve = document.createElement("button");
        resolve.textContent = "Resoudre";
        resolve.disabled = ticket.resolved;
        resolve.onclick = () => {
            tickets[i].resolved = true;
            save();
        };

        const remove = document.createElement("button");
        remove.textContent = "Supprimer";
        remove.onclick = () => {
            tickets.splice(i, 1);
            save();
        };

        div.append(title, info, resolve, " ", remove);
        container.appendChild(div);
    });
}

function save() {
    localStorage.setItem("tickets", JSON.stringify(tickets));
    render();
}

document.getElementById("ticketForm").addEventListener("submit", e => {
    e.preventDefault();

    tickets.push({
        title: document.getElementById("title").value,
        category: document.getElementById("category").value,
        priority: document.getElementById("priority").value,
        resolved: false
    });

    e.target.reset();
    save();
});

render();
