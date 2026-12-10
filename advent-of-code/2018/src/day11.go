package main

import (
	"fmt"
	"strings"
	"utils"
)

const fuelGridSize = 300

func solveDay11(input string) {
	serial := utils.Atoi(strings.TrimSpace(input))
	grid := make([][]int, fuelGridSize)
	for x := range grid {
		grid[x] = make([]int, fuelGridSize)
		for y := range grid[x] {
			rackID := x + 1 + 10
			grid[x][y] = utils.GetDigit((rackID*(y+1)+serial)*rackID, 3) - 5
		}
	}

	power, x, y := strongestFuelSquare(grid, 3)
	fmt.Println(power, x, y)

	var bestPower, bestX, bestY, bestSize int
	for size := 1; size <= fuelGridSize; size++ {
		fmt.Println(size)
		power, x, y := strongestFuelSquare(grid, size)
		if power > bestPower {
			bestPower, bestX, bestY, bestSize = power, x, y, size
		}
	}
	fmt.Println(bestPower, bestX, bestY, bestSize)
}

func strongestFuelSquare(grid [][]int, size int) (power, cellX, cellY int) {
	for x := 0; x+size <= len(grid); x++ {
		for y := 0; y+size <= len(grid[x]); y++ {
			total := 0
			for dx := 0; dx < size; dx++ {
				for dy := 0; dy < size; dy++ {
					total += grid[x+dx][y+dy]
				}
			}
			if total > power {
				power, cellX, cellY = total, x+1, y+1
			}
		}
	}
	return power, cellX, cellY
}
