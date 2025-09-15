import 'dart:io';
import 'dart:math';

Future<void> main() async {
  bool playAgain = true;

  while (playAgain) {
    print("Выберите режим игры:");
    print("1. Игрок против игрока");
    print("2. Игрок против робота");
    print("Введите 1 или 2:");

    String? modeInput = stdin.readLineSync();
    int gameMode = 0;
    try {
      gameMode = int.parse(modeInput ?? '');
      if (gameMode != 1 && gameMode != 2) {
        throw FormatException();
      }
    } catch (e) {
      print("Некорректный ввод. Запуск режима 'Игрок против игрока'.");
      gameMode = 1;
    }

    print("Введите размер игрового поля (N для поля NxN):");
    String? sizeInput = stdin.readLineSync();
    int size = 3;
    try {
      size = int.parse(sizeInput ?? '');
      if (size < 3) {
        print("Минимальный размер поля 3. Установлен размер 3.");
        size = 3;
      }
    } catch (e) {
      print("Некорректный ввод. Установлен размер по умолчанию 3.");
      size = 3;
    }

    List<List<String>> board = List.generate(size, (i) => List.generate(size, (j) => ' '));
    String currentPlayer = 'X';
    bool gameEnded = false;

    if (gameMode == 1) {
       Random random = Random();
       currentPlayer = random.nextBool() ? 'X' : 'O';
       print("Первым ходит игрок $currentPlayer");
    }

    while (!gameEnded) {
      printBoard(board);

      bool validMove = false;
      int row = -1, col = -1;

      if (gameMode == 1 || currentPlayer == 'X') {
        print("Игрок $currentPlayer, введите номер строки и столбца (например, 1 2):");
        while (!validMove) {
          try {
            String? input = stdin.readLineSync();
            List<String> parts = input!.split(' ');
            if (parts.length != 2) {
              throw FormatException();
            }
            row = int.parse(parts[0]) - 1;
            col = int.parse(parts[1]) - 1;

            if (row >= 0 && row < size && col >= 0 && col < size && board[row][col] == ' ') {
              validMove = true;
            } else {
              print("Некорректный ход. Введите снова:");
            }
          } catch (e) {
            print("Ошибка ввода. Пожалуйста, введите два числа, разделенные пробелом:");
          }
        }
      } else {
        print("Ход робота (O)...");
        await Future.delayed(Duration(milliseconds: 500));
        List<int> move = findBestMove(board, size);
        row = move[0];
        col = move[1];
        print("Робот выбрал: ${row + 1} ${col + 1}");
      }

      board[row][col] = currentPlayer;

      if (checkWin(board, size, currentPlayer)) {
        printBoard(board);
        if (gameMode == 2 && currentPlayer == 'O') {
          print("Робот (O) победил!");
        } else {
          print("Игрок $currentPlayer победил!");
        }
        gameEnded = true;
      } else if (isBoardFull(board, size)) {
        printBoard(board);
        print("Ничья!");
        gameEnded = true;
      }

      currentPlayer = (currentPlayer == 'X') ? 'O' : 'X';
    }

    print("\nХотите сыграть ещё раз? (y/n):");
    String? playAgainInput = stdin.readLineSync()?.toLowerCase();
    playAgain = (playAgainInput == 'y' || playAgainInput == 'yes');
  }

  print("Спасибо за игру!");
}

void printBoard(List<List<String>> board) {
  int size = board.length;
  print("\n");
  stdout.write("  ");
  for (int j = 0; j < size; j++) {
    stdout.write(" ${j + 1} ");
  }
  print("");

  for (int i = 0; i < size; i++) {
    stdout.write("${i + 1} ");
    for (int j = 0; j < size; j++) {
      stdout.write("${board[i][j]}");
      if (j < size - 1) stdout.write(" | ");
    }
    print("");
    if (i < size - 1) {
      stdout.write("  ");
      for (int j = 0; j < size; j++) {
        stdout.write("---");
        if (j < size - 1) stdout.write("+");
      }
      print("");
    }
  }
  print("\n");
}

bool checkWin(List<List<String>> board, int size, String player) {
  for (int i = 0; i < size; i++) {
    bool rowWin = true;
    for (int j = 0; j < size; j++) {
      if (board[i][j] != player) {
        rowWin = false;
        break;
      }
    }
    if (rowWin) return true;
  }

  for (int j = 0; j < size; j++) {
    bool colWin = true;
    for (int i = 0; i < size; i++) {
      if (board[i][j] != player) {
        colWin = false;
        break;
      }
    }
    if (colWin) return true;
  }

  bool diag1Win = true;
  bool diag2Win = true;
  for (int i = 0; i < size; i++) {
    if (board[i][i] != player) {
      diag1Win = false;
    }
    if (board[i][size - 1 - i] != player) {
      diag2Win = false;
    }
  }
  return diag1Win || diag2Win;
}

bool isBoardFull(List<List<String>> board, int size) {
  for (int i = 0; i < size; i++) {
    for (int j = 0; j < size; j++) {
      if (board[i][j] == ' ') {
        return false;
      }
    }
  }
  return true;
}

List<int> findBestMove(List<List<String>> board, int size) {
  int bestScore = -1000;
  List<int> bestMove = [-1, -1];

  for (int i = 0; i < size; i++) {
    for (int j = 0; j < size; j++) {
      if (board[i][j] == ' ') {
        board[i][j] = 'O';
        int score = minimax(board, size, 0, false);
        board[i][j] = ' ';
        if (score > bestScore) {
          bestScore = score;
          bestMove = [i, j];
        }
      }
    }
  }
  return bestMove;
}

int minimax(List<List<String>> board, int size, int depth, bool isMaximizing) {
  if (checkWin(board, size, 'O')) return 10 - depth;
  if (checkWin(board, size, 'X')) return depth - 10;
  if (isBoardFull(board, size)) return 0;

  if (isMaximizing) {
    int bestScore = -1000;
    for (int i = 0; i < size; i++) {
      for (int j = 0; j < size; j++) {
        if (board[i][j] == ' ') {
          board[i][j] = 'O';
          int score = minimax(board, size, depth + 1, false);
          board[i][j] = ' ';
          bestScore = max(bestScore, score);
        }
      }
    }
    return bestScore;
  } else {
    int bestScore = 1000;
    for (int i = 0; i < size; i++) {
      for (int j = 0; j < size; j++) {
        if (board[i][j] == ' ') {
          board[i][j] = 'X';
          int score = minimax(board, size, depth + 1, true);
          board[i][j] = ' ';
          bestScore = min(bestScore, score);
        }
      }
    }
    return bestScore;
  }
}

int max(int a, int b) => a > b ? a : b;
int min(int a, int b) => a < b ? a : b;