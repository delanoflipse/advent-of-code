module advent_of_code
    implicit none 
    
    type :: vec2
        integer :: x
        integer :: y
    end type vec2

    type :: line_segment
        type(vec2) :: start
        type(vec2) :: end
    end type line_segment

    integer, parameter :: LongType = selected_int_kind (12)

contains

    subroutine get_line_count(filename, n)
        character(len=*), intent(in) :: filename
        integer, intent(out) :: n

        integer :: ios, unit
        character(len=256) :: line
        
        n = 0
        ! Using specific unit numbers is okay, but 'newunit' is safer in modern Fortran
        open(newunit=unit, file=filename, status='old', action='read', iostat=ios)
        do
            read(unit, '(A)', iostat=ios) line
            if (ios /= 0) exit
            n = n + 1
        end do
        close(unit)
    end subroutine get_line_count

    subroutine parse_file(filename, points, n)
        character(len=*), intent(in) :: filename
        type(vec2), allocatable, intent(out) :: points(:)
        integer, intent(out) :: n

        integer :: ios, i, unit
        character(len=256) :: line

        ! 1. Get the count first
        call get_line_count(filename, n)

        ! 2. Allocate the array
        allocate(points(n))
        
        ! 3. Read the data
        open(newunit=unit, file=filename, status='old', action='read', iostat=ios)
        
        do i = 1, n
            read(unit, '(A)', iostat=ios) line
            if (ios /= 0) exit
            read(line, *) points(i)%x,points(i)%y
        end do
        close(unit)
    end subroutine parse_file

    subroutine create_line_segments(points, n, segments)
        type(vec2), allocatable, intent(in) :: points(:)
        integer, intent(in) :: n
        type(line_segment), allocatable, intent(out) :: segments(:)
        integer :: i, j

        allocate(segments(n))
        do i = 1, n
            j = i + 1
            if (j > n) j = 1
            segments(i)%start = points(i)
            segments(i)%end = points(j)
        end do
    end subroutine create_line_segments

    subroutine star1(points, n)
        ! Placeholder for star1 implementation
        type(vec2), allocatable, intent(in) :: points(:)
        integer, intent(in) :: n

        integer :: i, j
        type(vec2) :: p1, p2
        integer(LongType) :: max_area = 0
        integer(LongType) :: area, dx, dy
        

        print *, 'Found ', n, ' points.'


        do i = 1, n
            do j = i + 1, n
                p1 = points(i)
                p2 = points(j)
                dx = abs(p1%x - p2%x) + 1
                dy = abs(p1%y - p2%y) + 1
                area = dx * dy
                if (area > max_area) then
                    max_area = area
                end if
            end do
        end do

        print *, 'Maximum area between any two points is: ', max_area
    end subroutine star1

    subroutine star2(points, n)
        ! Placeholder for star2 implementation
        type(vec2), allocatable, intent(in) :: points(:)
        integer, intent(in) :: n
        integer :: i, j, k
        integer :: rect_left_x, rect_right_x, rect_top_y, rect_bottom_y
        integer :: left_line_x, right_line_x, top_line_y, bottom_line_y
        logical :: valid, is_horizontal, is_in_y, is_in_x, overlaps_x, overlaps_y
        type(vec2) :: p1, p2
        integer(LongType) :: max_area = 0
        integer(LongType) :: area, dx, dy
        type(line_segment), allocatable :: segments(:)
        type(line_segment) :: segment

        call create_line_segments(points, n, segments)

        do i = 1, n
            do j = i + 1, n
                p1 = points(i)
                p2 = points(j)

                ! Define rectangle corners
                rect_left_x = min(p1%x, p2%x)
                rect_right_x = max(p1%x, p2%x)
                rect_top_y = min(p1%y, p2%y)
                rect_bottom_y = max(p1%y, p2%y)

                valid = .true.

                do k = 1, n
                    segment = segments(k)
                    is_horizontal = (segment%start%y == segment%end%y)

                    top_line_y = max(segment%start%y, segment%end%y)
                    bottom_line_y = min(segment%start%y, segment%end%y)
                    left_line_x = min(segment%start%x, segment%end%x)
                    right_line_x = max(segment%start%x, segment%end%x)

                    if (is_horizontal) then
                        is_in_y = (bottom_line_y > rect_top_y) .and. (bottom_line_y < rect_bottom_y)
                        overlaps_x = .not. ((right_line_x <= rect_left_x) .or. (left_line_x >= rect_right_x))
                        if (is_in_y .and. overlaps_x) then
                            valid = .false.
                        end if
                    else
                        is_in_x = (left_line_x > rect_left_x) .and. (left_line_x < rect_right_x)
                        overlaps_y = .not. ((top_line_y <= rect_top_y) .or. (bottom_line_y >= rect_bottom_y))
                        if (is_in_x .and. overlaps_y) then
                            valid = .false.
                        end if
                    end if

                    if (.not. valid) exit
                end do

                if (.not. valid) cycle

                dx = rect_right_x - rect_left_x + 1
                dy = rect_bottom_y - rect_top_y + 1
                
                area = dx * dy

                if (area > max_area) then
                    max_area = area
                end if
            end do
        end do

        print *, 'Maximum area between any two points without others inside is: ', max_area

    end subroutine star2
end module advent_of_code

program day9
    use advent_of_code
    implicit none

    integer :: n
    type(vec2), allocatable :: points(:)

    ! character(len=*), parameter :: filename = 'test.txt'
    character(len=*), parameter :: filename = 'input.txt'

    call parse_file(filename, points, n)
    call star1(points, n)
    call star2(points, n)

end program day9