package main

import (
	"fmt"
	"strings"
	"utils"
)

func getDist(a, b []int, second int) int {
	distX := (a[0] + a[2]*second) - (b[0] + b[2]*second)
	distY := (a[1] + a[3]*second) - (b[1] + b[3]*second)
	return utils.Abs(distX) + utils.Abs(distY)
}

func solveDay10(input string) {
	// Part 1
	lines := utils.Lines(input)
	points := make([][]int, len(lines))

	for i, line := range lines {
		split := utils.RegSplit(line, "[=< ,>]+")
		points[i] = []int{utils.Atoi(split[1]), utils.Atoi(split[2]), utils.Atoi(split[4]), utils.Atoi(split[5])}
	}

	lastDistance := getDist(points[0], points[1], 0)
	nextDistance := getDist(points[0], points[1], 1)
	second := 2
	for nextDistance < lastDistance {
		lastDistance = nextDistance
		nextDistance = getDist(points[0], points[1], second)
		second++
	}
	fmt.Println("Closest second:", second)
	/*
		Being close doesn't mean that it's the final position, but at least we know it should be close to it.
		For that reason, we will analyze some offsets
		In my case the offset was -3
	*/

	for offset := -5; offset < 5; offset++ {
		fmt.Printf("Second %d:\n%s", second+offset, render(points, second+offset))
	}
}

func render(points [][]int, second int) string {
	stars := make(map[[2]int]bool, len(points))
	var minX, maxX, minY, maxY int
	for i, point := range points {
		x, y := point[0]+second*point[2], point[1]+second*point[3]
		stars[[2]int{x, y}] = true
		if i == 0 || x < minX {
			minX = x
		}
		if i == 0 || x > maxX {
			maxX = x
		}
		if i == 0 || y < minY {
			minY = y
		}
		if i == 0 || y > maxY {
			maxY = y
		}
	}
	var picture strings.Builder
	for y := minY; y <= maxY; y++ {
		for x := minX; x <= maxX; x++ {
			if stars[[2]int{x, y}] {
				picture.WriteByte('#')
			} else {
				picture.WriteByte(' ')
			}
		}
		picture.WriteByte('\n')
	}
	return picture.String()
}
