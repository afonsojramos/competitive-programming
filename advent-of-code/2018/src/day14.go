package main

import (
	"fmt"
	"log"
	"strconv"
	"strings"
	"time"
	"utils"
)

func tenRecipesAfter(iterations int) {
	recipies := []int{3, 7}

	elf1 := 0
	elf2 := 1

	for i := 0; i < iterations+10; i++ {
		newRecipies := recipies[elf1] + recipies[elf2]
		temp := strconv.Itoa(newRecipies)
		for _, v := range temp {
			recipies = append(recipies, int(v-48))
		}

		elf1 = (elf1 + 1 + recipies[elf1]) % len(recipies)
		elf2 = (elf2 + 1 + recipies[elf2]) % len(recipies)

	}

	fmt.Println(recipies[iterations : iterations+10])
}

func findRecipeSequence(sequence []int) {
	recipies := []int{3, 7}
	for start := 0; start+len(sequence) <= len(recipies); start++ {
		if testEq(recipies[start:start+len(sequence)], sequence) {
			fmt.Println(start)
			return
		}
	}
	elf1, elf2 := 0, 1
	for {
		for _, digit := range strconv.Itoa(recipies[elf1] + recipies[elf2]) {
			recipies = append(recipies, int(digit-'0'))
			start := len(recipies) - len(sequence)
			if start >= 0 && testEq(recipies[start:], sequence) {
				fmt.Println(start)
				return
			}
		}

		elf1 = (elf1 + 1 + recipies[elf1]) % len(recipies)
		elf2 = (elf2 + 1 + recipies[elf2]) % len(recipies)
	}
}

func testEq(a, b []int) bool {

	// If one is nil, the other must also be nil.
	if (a == nil) != (b == nil) {
		return false
	}

	if len(a) != len(b) {
		return false
	}

	for i := range a {
		if a[i] != b[i] {
			return false
		}
	}

	return true
}

func solveDay14(input string) {
	input = strings.TrimSpace(input)
	sequence := make([]int, 0, len(input))
	for _, digit := range input {
		if digit < '0' || digit > '9' {
			log.Fatal("expected decimal recipe digits")
		}
		sequence = append(sequence, int(digit-'0'))
	}
	iterations := utils.Atoi(input)
	t0 := time.Now()
	tenRecipesAfter(iterations)
	t1 := time.Now()
	fmt.Println(t1.Sub(t0))
	findRecipeSequence(sequence)
	t2 := time.Now()
	fmt.Println(t2.Sub(t1))
	fmt.Println()
}
