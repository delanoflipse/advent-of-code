package days:
  package day01:
    def radix(pos: Int, divisor: Int = 100): Int = (((pos % divisor) + divisor) % divisor)

    def star1(lines: Iterator[String]): Unit =
      var position: Int = 50
      var password: Int = 0

      lines.foreach(x => {
        x match 
          case s"L$l" => position -= l.toInt
          case s"R$r" => position += r.toInt
          case _ => position = position

        position = radix(position)

        if (position == 0) {
          password += 1
        }
      })

      println("password star1: " + password)
    
    val MAX_ROTATIONS = 99;
    def rotateDialLeft(pos: Int, rotations: Int): (Int, Int) = rotations match
      case 0 => (pos, 0)
      case _ => pos match
        case MAX_ROTATIONS => {
          val (endPos, passedZero) = rotateDialLeft(0, rotations - 1)
          (endPos, passedZero + 1)
        }
        case _ => rotateDialLeft(pos + 1, rotations - 1)
      
    def rotateDialRight(pos: Int, rotations: Int): (Int, Int) = rotations match
      case 0 => (pos, 0)
      case _ => pos match
        case 1 => {
          val (endPos, passedZero) = rotateDialRight(0, rotations - 1)
          (endPos, passedZero + 1)
        }
        case 0 => rotateDialRight(MAX_ROTATIONS, rotations - 1)
        case _ => rotateDialRight(pos - 1, rotations - 1)


    def rotateDial(pos: Int, rotations: Int): (Int, Int) = rotations match
      case _ if rotations < 0 => rotateDialRight(pos, -rotations)
      case _ if rotations > 0 => rotateDialLeft(pos, rotations)
      case _ => (pos, 0)

    def star2(lines: Iterator[String]): Unit =
      var position: Int = 50
      var password: Int = 0

      lines.foreach(x => 
        var move: Int = 0

        x match 
          case s"L$l" => move = -l.toInt
          case s"R$r" => move = r.toInt
        

        val (newPosition, passedZero) = rotateDial(position, move)
        // println(s"positionBefore: $position, moved: $move, newPosition: $newPosition, passedZero: $passedZero")
        password += passedZero
        position = newPosition
      )

      println("password star2: " + password)
