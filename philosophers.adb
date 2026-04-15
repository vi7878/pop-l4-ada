with Ada.Text_IO; use Ada.Text_IO;
with Ada.Numerics.Float_Random; use Ada.Numerics.Float_Random;
procedure Philosophers is
   Num_Philosophers : constant := 5;
   Num_Meals        : constant := 3;
   protected type Fork is
      entry Pick_Up;
      procedure Put_Down;
   private
      Is_Free : Boolean := True;
   end Fork;
   protected body Fork is
      entry Pick_Up when Is_Free is
      begin
         Is_Free := False;
      end Pick_Up;

      procedure Put_Down is
      begin
         Is_Free := True;
      end Put_Down;
   end Fork;
   Forks : array (0 .. Num_Philosophers - 1) of Fork;
   task type Philosopher is
      entry Start (ID : Integer; Reversed : Boolean);
   end Philosopher;
   task body Philosopher is
      My_ID               : Integer;
      Is_Reversed         : Boolean;
      Left_Idx, Right_Idx : Integer;
      Gen                 : Generator;
   begin
      accept Start (ID : Integer; Reversed : Boolean) do
         My_ID       := ID;
         Is_Reversed := Reversed;
      end Start;
      Left_Idx  := My_ID;
      Right_Idx := (My_ID + 1) mod Num_Philosophers;
      Reset (Gen);
      for I in 1 .. Num_Meals loop
         Put_Line ("[" & Integer'Image(My_ID) & " ] is thinking...");
         delay Duration (Random(Gen) * 0.3 + 0.1);
         if not Is_Reversed then
            Forks(Left_Idx).Pick_Up;
            Forks(Right_Idx).Pick_Up;
         else
            Forks(Right_Idx).Pick_Up;
            Forks(Left_Idx).Pick_Up;
         end if;
         Put_Line ("[" & Integer'Image(My_ID) & " ] has both forks. EATING meal" & Integer'Image(I));
         delay Duration (Random(Gen) * 0.2 + 0.1);
         Forks(Left_Idx).Put_Down;
         Forks(Right_Idx).Put_Down;
         Put_Line ("[" & Integer'Image(My_ID) & " ] released forks.");
      end loop;
      Put_Line ("[" & Integer'Image(My_ID) & " ] finished all meals.");
   end Philosopher;
   Phils : array (0 .. Num_Philosophers - 1) of Philosopher;
begin
   Put_Line ("=== Method 1: Asymmetric (Fork-Swap) ===");
   for I in 0 .. Num_Philosophers - 1 loop
      Phils(I).Start (ID => I, Reversed => (I = 0));
   end loop;
end Philosophers;
