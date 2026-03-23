// sorting-hat.js

document.addEventListener("DOMContentLoaded", function () {

  const button = document.getElementById("sorting_btn");
  const housesDiv = document.getElementById("houses");
  const parent = document.getElementById("parent");

  // Hidden input where final house is stored (sent to Flask)
  const houseInput = document.getElementById("house-value");

  const houses = ["GRYFFINDOR", "SLYTHERIN", "HUFFLEPUFF", "RAVENCLAW"];

  button.addEventListener("click", function (event) {
    event.preventDefault();

    const randomIndex = Math.floor(Math.random() * houses.length);
    const selectedHouse = houses[randomIndex];

    // Hide radio buttons
    housesDiv.style.display = "none";

    // Show result
    const h3 = document.createElement("h3");
    h3.classList.add("sorted-house");
    h3.innerText = selectedHouse;

    parent.appendChild(h3);

    // 🔑 THIS IS THE MOST IMPORTANT LINE
    houseInput.value = selectedHouse;
  });

});
