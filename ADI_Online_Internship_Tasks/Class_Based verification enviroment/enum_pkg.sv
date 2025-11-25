package enum_pkg;

  // Enum for ALU operations
  typedef enum logic [3:0] { 
    ADDITION = 4'd0, 
    SUBTRACTION = 4'd1, 
    MULTIPLICATION = 4'd2,
    DIVISION = 4'd3, 
    AND = 4'd4, 
    OR = 4'd5,
    NAND = 4'd6, 
    NOR = 4'd7, 
    XOR = 4'd8, 
    XNOR = 4'd9, 
    EQU_CMP = 4'D10,
    GREATER_CMP = 4'd11, 
    LESS_CMP = 4'd12,
    SHIFT_RIGHT = 4'd13,
    SHIFT_LEFT = 4'd14,
    DEFAULT = 4'd15  
  } ALU_state;
    
endpackage
