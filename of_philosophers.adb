with Ada.Text_IO; use Ada.Text_IO;
with Ada.Numerics.Float_Random; use Ada.Numerics.Float_Random;
procedure Of_Philosophers is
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
   protected Waiter is
      entry Request_Seat;
      procedure Release_Seat;
   private
      Available_Seats : Integer := Num_Philosophers - 1;
   end Waiter;
   protected body Waiter is
      entry Request_Seat when Available_Seats > 0 is
      begin
         Available_Seats := Available_Seats - 1;
      end Request_Seat;
      procedure Release_Seat is
      begin
         Available_Seats := Available_Seats + 1;
      end Release_Seat;
   end Waiter;
   task type Philosopher is
      entry Start (ID : Integer);
   end Philosopher;
   task body Philosopher is
      My_ID               : Integer;
      Left_Idx, Right_Idx : Integer;
      Gen                 : Generator;
   begin
      accept Start (ID : Integer) do
         My_ID := ID;
      end Start;
      Left_Idx  := My_ID;
      Right_Idx := (My_ID + 1) mod Num_Philosophers;
      Reset (Gen);
      for I in 1 .. Num_Meals loop
         Put_Line ("[" & Integer'Image(My_ID) & " ] is thinking...");
         delay Duration (Random(Gen) * 0.3 + 0.1);
         Waiter.Request_Seat;
         Forks(Left_Idx).Pick_Up;
         Forks(Right_Idx).Pick_Up;
         Put_Line ("[" & Integer'Image(My_ID) & " ] has both forks. EATING meal" & Integer'Image(I));
         delay Duration (Random(Gen) * 0.2 + 0.1);
         Forks(Left_Idx).Put_Down;
         Forks(Right_Idx).Put_Down;
         Waiter.Release_Seat;
         Put_Line ("[" & Integer'Image(My_ID) & " ] released forks and left the table.");
      end loop;
      Put_Line ("[" & Integer'Image(My_ID) & " ] finished all meals.");
   end Philosopher;
   Phils : array (0 .. Num_Philosophers - 1) of Philosopher;
begin
   Put_Line ("=== Method 2: Waiter (Token Semaphore) ===");
   for I in 0 .. Num_Philosophers - 1 loop
      Phils(I).Start (ID => I);
   end loop;
end Of_Philosophers;
