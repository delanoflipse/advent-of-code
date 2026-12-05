package main

import (
	"bufio"
	"log"
	"os"
	"time"
)

func getInputFilePath() string {
	inputFile := os.Getenv("INPUT")
	if inputFile == "" {
		inputFile = "input/input.txt"
	}
	return inputFile
}

func readFileLines(filePath string) ([]string, error) {
	file, err := os.Open(filePath)
	if err != nil {
		return nil, err
	}
	defer file.Close()

	var lines []string
	scanner := bufio.NewScanner(file)
	for scanner.Scan() {
		lines = append(lines, scanner.Text())
	}

	if err := scanner.Err(); err != nil {
		return nil, err
	}

	return lines, nil
}

func linesToGrid(lines []string) [][]rune {
	grid := make([][]rune, len(lines))
	for i, line := range lines {
		grid[i] = []rune(line)
	}
	return grid
}

func main() {
	lines, err := readFileLines(getInputFilePath())
	if err != nil {
		log.Fatalf("Failed to read file: %v", err)
	}

	start := time.Now()
	result := star1(lines)
	elapsed := time.Since(start)
	log.Printf("Star 1 result: %d", result)
	log.Printf("Star 1 took %s", elapsed)

	start = time.Now()
	result2 := star2(lines)
	elapsed = time.Since(start)
	log.Printf("Star 2 result: %d", result2)
	log.Printf("Star 2 took %s", elapsed)
}

func star1(lines []string) int {
	grid := linesToGrid(lines)
	height := len(grid)
	width := len(grid[height-1])
	counter := 0

	// For each row, start from second row
	for y := 1; y < len(grid); y++ {
		// For each column
		for x := range width {
			upValue := grid[y-1][x]
			value := grid[y][x]

			if upValue == 'S' || upValue == '|' {
				if value == '^' {
					counter++
					grid[y][x] = 'X'
					grid[y][x-1] = '|'
					grid[y][x+1] = '|'
				} else {
					grid[y][x] = '|'
				}
			}
		}
	}

	return counter
}

func emptyTimelineGrid(width int, height int) [][]int {
	grid := make([][]int, height)
	for i := range grid {
		grid[i] = make([]int, width)
	}
	return grid
}

func findStartingPos(line string) int {
	for index, char := range line {
		if char == 'S' {
			return index
		}
	}

	return -1
}

func star2(lines []string) int64 {
	grid := linesToGrid(lines)
	height := len(grid)
	width := len(grid[height-1])
	timelineGrid := emptyTimelineGrid(width, height)

	// On the first line, map 'S' to 1 timeline
	startPosition := findStartingPos(lines[0])
	timelineGrid[0][startPosition] = 1

	// For each row, start from second row
	for y := 1; y < height; y++ {
		// For each column
		for x := range width {
			upValue := timelineGrid[y-1][x]
			gridValue := grid[y][x]

			// If our up cell has timelines flowing into it
			if upValue == 0 {
				continue
			}

			// Split if we reach a '^' in the original grid
			if gridValue == '^' {
				// Split timelines to left and right
				timelineGrid[y][x-1] += upValue
				timelineGrid[y][x+1] += upValue
			} else {
				// Otherwise, continue flowing down
				timelineGrid[y][x] += upValue
			}
		}
	}

	// Sum all timelines that reached the bottom row
	var counter int64 = 0
	for x := range width {
		counter += int64(timelineGrid[height-1][x])
	}

	return counter
}
