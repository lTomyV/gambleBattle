$(function () {
    function display(bool) {
        if (bool) {
            $("#container").show();
        } else {
            $("#container").hide();
        }
    }

    display(false)

    window.addEventListener('message', function (event) {
        var item = event.data;
        if (item.type === "ui") {
            if (item.status == true) {
                display(true)
            } else {
                display(false)
            }
        } else if (item.type === "addNewGame") {
            // Creates a new openGameDiv with all the new game variables
            let openGameDiv = document.createElement("div")
            openGameDiv.className = "openGameDiv animated-button1"
            openGameDiv.id = item.mapName
            openGameDiv.innerHTML = `
				<span></span>
				<span></span>
				<span></span>
				<span></span>
				<div class="mapName">${item.mapName}:</div>
				<div class="reward">REWARD: $${Number(item.reward).toLocaleString()}</div>
				<div class="players">1/${item.players}</div>
				<div class="joinPrice">COST: $${Number(item.joinCost).toLocaleString()}</div>
				<button maxSize="${item.players}" joinPrice="${item.joinCost}" map="${item.mapName}" class="button">JOIN</button>
			`
            // Adds the new openGameDiv to the openGamesDiv
            document.getElementById("container").appendChild(openGameDiv)
        } else if (item.type === "removeGame") {
            // Removes the game from the openGamesDiv
            document.getElementById(item.mapName).remove()
        } else if (item.type === "updateQueue") {
            // Updates the value shown in the div with the ID of the mapName and the class of players
            document.getElementById(item.mapName).getElementsByClassName("players")[0].innerHTML = `${item.queueStr}`
            // Keep showing button
            document.getElementById(item.mapName).getElementsByClassName("button")[0].style = "display: block; text-align: center;"
        } else if (item.type === "updateQueueAndHideButton") {
            // Updates the value shown in the div with the ID of the mapName and the class of players
            document.getElementById(item.mapName).getElementsByClassName("players")[0].innerHTML = `${item.queueStr}`
            // Hide the button from the div
            document.getElementById(item.mapName).getElementsByClassName("button")[0].style.display = "none"
        } else if (item.type === "gameStarted") {
            // Removes the game from the openGamesDiv
            document.getElementById(item.mapName).remove()
        } else if (item.type === "updateMyButton") {
            // If item.status is true, it will change the button text to "Leave", otherwise will change the button text to "Join"
            if (item.status) {
                document.getElementById(item.mapName).getElementsByClassName("button")[0].innerHTML = "LEAVE"
            } else {
                document.getElementById(item.mapName).getElementsByClassName("button")[0].innerHTML = "JOIN"
            }
        }
    })

    // if the person uses the escape key, it will exit the resource
    document.onkeyup = function (data) {
        if (data.which == 27) {
            $.post('https://gambleBattle/exit', JSON.stringify({}));
            //display(false)
            return
        }
    };

    // When the player clicks on the button it sends the value of the map atribute to the server trough the post function
    $(document).on('click', '.button', function () {
        $.post('https://gambleBattle/main', JSON.stringify({
            map: this.getAttribute("map"),
            joinPrice: this.getAttribute("joinPrice"),
            maxSize: this.getAttribute("maxSize"),
        }));
        return;
    })


    /*
    // When the player clicks on the join button it will run this function
    $(".openGameDiv").click(function () {
        // Gets the mapName from the div ID
        let mapName = this.id
        // Sends the mapName to the server
        $.post('http://gambleBattle/main', JSON.stringify({
            map: mapName,
        }));
        return;
    })
    */
})