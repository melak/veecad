unit KicadWrite;

interface

uses Read, Classes, Types;

type TKicad2Writer = class
  protected
     FReader : TSymbolLibraryReader;
     Stream : TStream;
     SymbolRect : TRectangle;
     SymbolCentre : TFloatPoint;
     SymbolHeight : single;
     SymbolWidth : single;
     procedure LineOut( const Line : string );
     procedure EmitSymbol;
     procedure CalculateSymbolLocation;
     function FixCoordX( x : single ) : single;
     function FixCoordY( y : single ) : single;
  public
    property Reader : TSymbolLibraryReader read FReader write FReader;
    procedure WriteToFile( const FileName : string );
    procedure WriteToStream( S : TStream );

    constructor Create;
    destructor Destroy; override;
 end;


implementation

uses SysUtils, Rotations, Rectangles, Math, StrUtils;

type EKicadWriter = class( Exception );


// adjust an x coord to give Kicad2 Coord
// must call CalculateSymbolLocation before this is valie
function TKicad2Writer.FixCoordX( x : single ) : single;
begin
  result := 1.27 * (x - SymbolCentre.x);
end;

// adjust a y coord to give Kicad2 Coord
// must call CalculateSymbolLocation before this is valie
function TKicad2Writer.FixCoordY( y : single ) : single;
begin
  result := 1.27 * (SymbolCentre.y -y);
end;

// adjust a length
function FixLength( L : single ) : single;
begin
  result := 1.27 * L;
end;

procedure ArcToStartMidEnd( Arc : TArc; var Start, Mid, EndP : TFloatPoint );
var
  xy : single;
begin
  // quadrants have mid point x and y of sin(45) == cos(45) == 0.7071
  xy := 0.7071 * Arc.radius;

  // assume all arcs are quadrants
  // top right  CORRECT!
  if Arc.StartAngleDegrees = 0 then begin
    Start.x := arc.radius;
    Start.y := 0;
    Endp.x := 0;
    Endp.y := -arc.radius;
    Mid.x := xy;
    Mid.y := -xy;
  end
  // top left
  else if Arc.StartAngleDegrees = 90 then begin
    Start.x := 0;
    Start.y := -arc.radius;
    Endp.x := -arc.radius;
    Endp.y := 0;
    Mid.x := -xy;
    Mid.y := -xy;
  end
  // bottom left  ** CORRECT **
  else if Arc.StartAngleDegrees = 180 then begin
    Start.x := -arc.radius;
    Start.y := 0;
    Endp.x := 0;
    Endp.y := arc.radius;
    Mid.x := -xy;
    Mid.y := xy;
  end
  // bottom right  ** IN PROGRESS **
  else if Arc.StartAngleDegrees = 270 then begin
    Start.x := 0;
    Start.y := arc.radius;
    Endp.x := arc.radius;
    Endp.y := 0;
    Mid.x := xy;
    Mid.y := xy;
  end
  else begin
    raise Exception.CreateFmt('Arc start angle %n not allowed', [Arc.StartAngleDegrees] );
  end;

 	// move center from 0,0 to correct cords
	Start.x := start.x + arc.centre.x;
	Start.y := start.y + arc.centre.y;

	Mid.x := Mid.x + arc.centre.x;
	Mid.y := Mid.y + arc.centre.y;

	Endp.x := Endp.x + arc.centre.x;
	Endp.y := Endp.y + arc.centre.y;
end;


procedure TKicad2Writer.LineOut( const Line : string );
const
    CRLF : array[0..1] of ansichar = ( #13, #10 );
var
   oString: UTF8String;
begin
   oString := UTF8String(Line);
   Stream.WriteBuffer(oString[1], length(oString) * sizeof(ansichar) );
   Stream.WriteBuffer(CRLF, 2 * sizeof(ansichar) );
end;

constructor TKicad2Writer.Create;
begin


end;

destructor TKicad2Writer.Destroy;
begin
    inherited;
end;


procedure TKicad2Writer.WriteToFile( const FileName : string );
var
    FileStream : TFileStream;
begin
    FileStream := TFileStream.Create( FileName, fmCreate  );
    try
        WriteToStream( FileStream )
    finally
        FileStream.Free;
    end;
end;

procedure TKicad2Writer.WriteToStream(S: TStream);
begin
    if not Assigned( FReader ) then begin
        raise EKicadWriter.Create( 'Reader not assigned' );
    end;

    Stream := S;

    // emit library file preamble
    LineOut( '( kicad_symbol_lib' );     // opening bracket of entire library file
    LineOut( 	'(version 20231120)' );
    LineOut( '(generator "VeeCAD Convert from TinyCAD")' );
	  LineOut( '(generator_version "8.0")' );

    // emit components
    while not FReader.EOF do begin
        EmitSymbol;
        FReader.Next;
    end;

    // closing bracket of entire library
    LineOut( ')' );
end;

procedure TKicad2Writer.EmitSymbol;
var
  Line : string;
  Section : integer;
  Polygon : TPolygon;
  Index : integer;
  pt : integer;
  PolyPoint : TFloatPoint;
  Circle : TCircle;
  R : TRectangle;
  Pin : TPin;
  Arc : TArc;
  Start, Mid, EndP : TFloatPoint;
  Polypos : TFloatPoint;

const
  RotationToDegree : array[TRotation] of integer = (0, 90, 180, 270 );

  // remove underscores from name of a symbol or subsymbol
  function SafeName( name : string ) : string;
  begin
    result := StringReplace( name, '_', '', [rfReplaceAll] );
  end;

begin
  // find the symbol centre, so we can adjust all coords to make
  // symbol symmetrical about (0,0)
  CalculateSymbolLocation;

  Line := ' (symbol "' + SafeName(FReader.Name) + '"';
  LineOut( Line );

  LineOut( ' (in_bom yes)' );
  LineOut( ' (on_board yes)' );

{
  // 		(property "Reference" "J"
			(at -5.08 8.89 0)
			(effects
				(font
					(size 1.27 1.27)
				)
				(justify right)
			)                             SymbolRect.TopLeft.y
		)
}
  LineOut( ' (property "Reference" "' + FReader.Reference + '"' );
  LineOut( Format(' (at %n %n 0)', [FixCoordX(SymbolCentre.x), FixCoordY(SymbolRect.TopLeft.y) + 3.81] ) );
  LineOut( '  )' );

  //*** TinyCadRead does not provide a Value - possibly we don't need?
  LineOut( Format( ' (property "Value" "%s"', [SafeName(FReader.Name)] ) );
  LineOut( Format(' (at %n %n 0)', [FixCoordX(SymbolCentre.x), FixCoordY(SymbolRect.TopLeft.y) + 1.27] ) );
  LineOut( '  )' );


  LineOut( ' (property "Footprint" "' + FReader.Package + '"' );
//  LineOut( Format('  (at 0 %n 0)', [1.27 + (SymbolHeight * 0.5)] ) );
  LineOut( '  (effects (hide yes) )' );
  LineOut( ' )' );

  LineOut( ' (property "Description" "' + FReader.Description + '"' );
  LineOut( Format('  (at 0 %n 0)', [3.84 + (SymbolHeight * 0.5)] ) );
  LineOut( '  (effects (hide yes) )' );
  LineOut( '  )' );

  LineOut( ' (property "Datasheet" "~" (effects (hide yes) ) )' );

////////////////////////

  // for each part of the new Kicad symbol we have lines and pins
  // TinyCAD assumes we have ONE SET OF ARTWORK for all sections, but with
  // different pins. Kicad2 requies a new drawing for each section,
  // so we reproduce the lines and arcs for each section.

  for Section := 0 to FReader.PartsPerPackage - 1 do begin

    // emit a symbol *unit" (i.e. part of the package)
    // I think the (symbol LM324_1_4 means unit 1, style 2. We only have one
    // style which we will call style 1. So, LM324_x_1 where x = 1,2,3,4
    Line := '  (symbol "' + SafeName(FReader.Name) + '_' + IntToStr(Section +1) + '_1"';
    LineOut( Line );

    // draw rectangles
    for Index := 0 to FReader.RectangleCount -1 do begin
      R := FReader.Rectangles[Index];
      LineOut( '   (rectangle' );
      LineOut( Format( '    (start %n %n)',
        [FixCoordX(R.TopLeft.x), FixCoordY(R.TopLeft.y)] ));

      LineOut( Format( '    (end %n %n)',
        [FixCoordX(R.BottomRight.x), FixCoordY(R.BottomRight.y)] ));

      LineOut( '    (fill (type background) )' ); // nice yellow fill for rectangle

      // finish the rectangle
      LineOut( '   )' );
    end;

    // draw polylines
    for Index := 0 to FReader.PolygonCount -1 do begin
      Polygon := FReader.Polygons[index];
      LineOut( '   (polyline' );
      LineOut( '   (pts' );
      Line := '   ';
      PolyPos := Polygon.Position;
      for pt := 0 to Polygon.PointCount -1 do begin
        PolyPoint := Polygon.Points[pt];
        Line := Line + Format( '   (xy %n %n)',
          [FixCoordX(PolyPos.x + PolyPoint.x), FixCoordY(PolyPos.y + PolyPoint.y)] );
      end;
      LineOut( Line );
      // finish the points\
      LineOut( '  )' );

      // finish the polyline
      LineOut( '   )' );
    end;

    // draw arcs
    for Index := 0 to FReader.ArcCount -1 do begin
      Arc := FReader.Arcs[Index];
      ArcToStartMidEnd( Arc, Start, Mid, EndP );
      LineOut( '   (arc' );
      LineOut( Format('   (start %n %n)',
        [FixCoordX(Start.x), FixCoordY(Start.y)] ));
      LineOut( Format('   (mid %n %n)',
        [FixCoordX(Mid.x), FixCoordY(Mid.y)] ));
      LineOut( Format('   (end %n %n)',
        [FixCoordX(EndP.x), FixCoordY(EndP.y)] ));
      // finish the arc
      LineOut( '   )' );
    end;

    // draw circles
    for index := 0 to FReader.CircleCount -1 do begin
      Circle := FReader.Circles[index];
      LineOut( '   (circle' );
      LineOut( Format( '   (center %n %n)',
        [FixCoordX(Circle.Centre.X), FixCoordY(Circle.Centre.Y)] ) );
      LineOut( Format( '   (radius %n)', [Circle.Radius] ) );
//      LineOut( '   (stroke (width 0) (type default) )' );
//      LineOut( '   (fill (type outline) )' );

     // finish the circle
      LineOut( '   )' );
    end;

{
  SYNTAX FOR CIRCLE
			(circle
				(center -0.635 -1.016)
				(radius 0.254)
				(stroke
					(width 0)
					(type default)
				)
				(fill
					(type outline)
				)
			)
}

    // draw text
{    // All other ANGLEs are stored in degrees except text angles in 1/10 degree.
			(text "1"
				(at -2.1336 1.2192 0)
				(effects
					(font
						(size 1.9812 1.9812)
					)
				)
			)
}
    // place the pins : check each pin to see if it is in this section
    for index := 0 to FReader.PinCount -1 do begin
      Pin := FReader.Pins[index];
      if Pin.Part = Section then begin
        LineOut( '   (pin unspecified line' ); // we don't bother with pin types
        LineOut( Format('   (at %n %n %d)',
          [FixCoordX(Pin.Position.X), FixCoordY(Pin.Position.Y), RotationToDegree[Pin.Rotation] ] ) );
        // All ANGLEs in Kicad are stored in degrees except text angles in 1/10 degree.

				LineOut( Format( '   (length %n)', [FixLength(Pin.Length)] ) );
        LineOut( Format( '   (name "%s")', [Pin.Name] ) );
        LineOut( Format( '   (number "%s")', [Pin.Number] ) );
        // finish pin
        LineOut( '   )' );
      end;
    end;

    // end the section
    LineOut( '  )' );
  end;

  // end the symbol
  LineOut ( ' )' );
end;

procedure ExtendRectangleByPoint( var Rect : TRectangle; Point : TFloatPoint );
begin
    if Rect.Topleft.x > Point.x then begin
        Rect.TopLeft.x := Point.X;
    end;
    if Rect.BottomRight.x < Point.x then begin
        Rect.BottomRight.x := Point.X
    end;
    if Rect.TopLeft.y > Point.y then begin
        Rect.TopLeft.y := Point.Y
    end;
    if Rect.BottomRight.y < Point.y then begin
        Rect.BottomRight.y := Point.y
    end;
end;

function AddPoints( Point1, Point2 : TFloatPoint ) : TFloatPoint;
begin
    result.X := Point1.X + Point2.X;
    result.Y := Point1.Y + Point2.Y;
end;

// ***********************************************
//              CALCULATE SYMBOL SIZE
// ***********************************************
{
  Calculates the class variables:
      SymbolTop
      SymbolBottom
      SymbolCentre

  These variables permitsother code to center the symbol and
  place name and designator text.
}

procedure TKicad2Writer.CalculateSymbolLocation;
var
    i : integer;
    Rect : TRectangle;
    Point : TFloatPoint;
    Pivot : TFloatPoint;
    Polygon : TPolygon;
    j : integer;
    CentreX, CentreY, radius : single;
begin
      // make the bounding rectangle "empty"
     SymbolRect.TopLeft.x := 100000;
     SymbolRect.TopLeft.y := 100000;
     SymbolRect.BottomRight.x := -100000;
     SymbolRect.BottomRight.y := -100000;

    // include pins into symbol area
    for i := 0 to FReader.PinCount - 1 do begin
        // pivot point
        Pivot := Reader.Pins[i].Position;
        ExtendRectangleByPoint( SymbolRect, Pivot );
    end;

    // include polygon points into symbol area
    for i := 0 to Reader.PolygonCount - 1 do begin
        Polygon := Reader.Polygons[i];
        for j := 0 to Polygon.PointCount - 1 do begin
            Point := AddPoints( Polygon.Position, Polygon.Points[j] );
            ExtendRectangleByPoint( SymbolRect, Point );
        end;
    end;

    // CIRCLES
    for i := 0 to Reader.CircleCount - 1 do begin

        CentreX := (Reader.Circles[i].Centre.x);
        CentreY := (Reader.Circles[i].Centre.y);
        Radius := (Reader.Circles[i].Radius);

        Rect.TopLeft.y := CentreY - Radius;
        Rect.TopLeft.x := CentreX - Radius;
        Rect.BottomRight.y := CentreY + Radius;
        Rect.BottomRight.x := CentreX + Radius;

        ExtendRectangle( SymbolRect, Rect );
    end;

    // RECTANGLES
    for i := 0 to Reader.RectangleCount - 1 do begin

        ExtendRectangle( SymbolRect, Reader.Rectangles[i] );
    end;

    // now we have a rectangle enclosing our component

    // work out centre of rectangle
    SymbolCentre.X := round(( SymbolRect.TopLeft.x + SymbolRect.BottomRight.x ) * 0.5);
    SymbolCentre.Y := round(( SymbolRect.TopLeft.y + SymbolRect.BottomRight.y ) * 0.5);
//    SnapPoint( SymbolCentre );

    // make sure symbol centre is snapped to whole millimetres. Later all
    // coords are multiplied by 1.27 to give a 25 mil grid.




    // see if the first pin is on grid when offset by symbol centre: if not,
    // move it on grid.
{
    if Reader.PinCount > 0 then begin

        // calculate the position of this pin when offset by SymbolCentre
        Point.x := ToMilsSnap(Reader.Pins[0].Position.x) - SymbolCentre.x;
        Point.y := ToMilsSnap(Reader.Pins[0].Position.y) - SymbolCentre.y;

        // nudge symbol centre if pin lies on a 25 mils grid - get it onto 50 mils grid
        if Abs(Point.x mod 50) > 12 then begin
            Inc( SymbolCentre.x, 25 );
        end;

        if Abs(Point.y mod 50) > 12 then begin
            Inc( SymbolCentre.y, 25 );
        end;
    end;
}
    // not used
    SymbolHeight := SymbolRect.BottomRight.y - SymbolRect.TopLeft.y;
    SymbolWidth := SymbolRect.BottomRight.x - SymbolRect.TopLeft.x;
end;


end.


