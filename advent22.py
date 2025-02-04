import itertools

a = ord(b'a')
A = ord(B'A')


def day3_puzzle_1():
    result = 0
    with open("src/input_3.txt", "rb") as fobj:
        for line in fobj:
            half = len(line) // 2
            data = set(line[:half])
            data.intersection_update(line[half:])
            key = data.pop()
            result += (27 + key - A) if key < a else (1 + key - a)  
    print("Day 3 Puzzle 1:", result)


def day3_puzzle_2():
    result = 0
    with open("src/input_3.txt", "rb") as fobj:
        for lines in itertools.batched(fobj, 3):
            s1, s2, s3 = map(set, (line[:-1] for line in lines))
            s1.intersection_update(s2)
            s1.intersection_update(s3)
            key = s1.pop()
            result += (27 + key - A) if key < a else (1 + key - a)
    print("Day 3 Puzzle 2:", result)


if __name__ == "__main__":
    day3_puzzle_1()
    day3_puzzle_2()
