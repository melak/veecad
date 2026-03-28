unit Rectangles;

interface

uses Types, Rotations, Read;
{
type TFloatPoint = record
    x : single;
    y : single;
end;

type TRectangle = record
    TopLeft : TFloatPoint;
    BottomRight : TFloatPoint;
end;
}
procedure NormalizeRect( var R : TRect );
//procedure RotateRect( var R : TRect; Angle : TRot );
procedure ExtendRectangle( var Rectangle : TRectangle; const Additional : TRectangle );


implementation

// ** arrange coords in normalised form *
// ensures left<=right, top<=bottom
// This is not a bounding rectangle
procedure NormalizeRect( var R : TRect );
var
    Temp : integer;
begin
    if R.Right < R.Left then begin
        Temp := R.Right;
        R.Right := R.Left;
        R.Left := Temp;
    end;
    if R.Bottom < R.Top then begin
        Temp := R.Bottom;
        R.Bottom := R.Top;
        R.Top := Temp;
    end;
end;

// ** Extend Rectangle so it encloses Additional Rectangle **
procedure ExtendRectangle( var Rectangle : TRectangle; const Additional : TRectangle );
begin
    if Additional.TopLeft.x < Rectangle.TopLeft.x then begin
        Rectangle.TopLeft.x := Additional.TopLeft.x;
    end;
    if Additional.BottomRight.x > Rectangle.BottomRight.x then begin
        Rectangle.BottomRight.x := Additional.BottomRight.x;
    end;
    if Additional.TopLeft.y < Rectangle.TopLeft.y then begin
        Rectangle.TopLeft.y := Additional.TopLeft.y;
    end;
    if Additional.BottomRight.y > Rectangle.BottomRight.y then begin
        Rectangle.BottomRight.y := Additional.BottomRight.y;
    end;
end;

end.

