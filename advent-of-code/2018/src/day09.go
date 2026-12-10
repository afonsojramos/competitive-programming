package main

import (
	"fmt"
	"log"
	"strings"
	"utils"
)

type marble struct {
	number int
	prev   *marble // Counter-Clockwise
	next   *marble // Clockwise
}

func removeMarble(mar *marble) *marble {
	mar.next.prev = mar.prev
	mar.prev.next = mar.next
	return mar
}

func insertAfter(mar *marble, number int) *marble {
	newMarble := &marble{number, mar, mar.next}
	mar.next.prev = newMarble
	mar.next = newMarble
	return newMarble
}

func solveDay09(input string) {
	var nPlayers, lastMarble int
	game := strings.TrimSpace(input)
	utils.Sscanf(game, "%d players; last marble is worth %d points", &nPlayers, &lastMarble)
	if nPlayers < 1 || lastMarble < 0 {
		log.Fatal("expected a positive player count and a nonnegative last marble")
	}
	lastMarble *= 100
	scores := make([]int, nPlayers)
	curr := &marble{0, nil, nil}
	curr.next = curr
	curr.prev = curr

	mar := 1
	for mar <= lastMarble {
		for nPlayer := 0; nPlayer < nPlayers && mar <= lastMarble; nPlayer++ {
			if mar%23 == 0 {
				scores[nPlayer] += mar                                           // MOD23 Case -> keeps marble & adds to score
				removed := removeMarble(curr.prev.prev.prev.prev.prev.prev.prev) // 7 marbles counter-clockwise removed
				scores[nPlayer] += removed.number                                // Adds removed marble to score
				curr = removed.next
			} else {
				curr = insertAfter(curr.next, mar)
			}
			mar++
		}
	}

	maxScore := 0
	for _, score := range scores {
		if score > maxScore {
			maxScore = score
		}
	}
	fmt.Println(maxScore)
}
