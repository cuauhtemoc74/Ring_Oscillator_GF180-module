/*
 * Copyright (c) 2024 Your Name: Cuauhtemoc Aguilera
 * SPDX-License-Identifier: Apache-2.0
 */

`default_nettype none

module tt_um_Ring_Oscillator_GF180 (
    input  wire [7:0] ui_in,    // Dedicated inputs
    output wire [7:0] uo_out,   // Dedicated outputs
    input  wire [7:0] uio_in,   // IOs: Input path
    output wire [7:0] uio_out,  // IOs: Output path
    output wire [7:0] uio_oe,   // IOs: Enable path (active high: 0=input, 1=output)
    input  wire       ena,      // always 1 when the design is powered, so you can ignore it
    input  wire       clk,      // clock
    input  wire       rst_n     // reset_n - low to reset
);


// All OUTPUT pins must be assigned. If not used, assign to 0.
    
// Super Top Bidirectional I/O Controls: as outputs
  assign uio_oe  = 8'b1111_1111;

// Super Top Bidirectional outputs to cero
     assign uio_out = 8'b0000_0000;

// Super Top Not Used Outputs
    assign uo_out [7:1] = 7'b0000_000;
	
// Super Top Bidirectional Inputs 

// All INPUT pins must be "USED" in the Top model. If not used in the design, just use these in the code;
	
  // List all UNUSED INPUTS to prevent warnings
	wire _unused = &{ui_in [7:1], uio_in[7:0], ena, clk, rst_n, 1'b0};

// Top Instance	
    Ring_Oscillator_GF180 #(.N(3) ) RO_NOT_ins (.en(ui_in [0]), .RO_out(uo_out [0]) );
        
    
endmodule
    
`default_nettype none

// ============================================================
// GF180 MCU Ring Oscillator
//
// - Parametrizable mediante N
// - N debe ser impar
// - Utiliza celdas estándar GF180
// - Incluye directivas KEEP para Yosys
// - Incluye enable para arrancar/detener la oscilación
//
// Librería:
// gf180mcu_fd_sc_mcu7t5v0
//
// Inversor:
// gf180mcu_fd_sc_mcu7t5v0__inv_1

// NAND de habilitación:
// gf180mcu_fd_sc_mcu7t5v0__nand2_1
//
// ============================================================


// ------------------------------------------------------------
// Ring Oscillator
// ------------------------------------------------------------
    // --------------------------------------------------------
    // N debe ser impar
    // --------------------------------------------------------
//    initial begin
//        if ((N % 2) == 0) begin
//            $error("Ring_Oscillator_param: N debe ser impar");
//        end
//    end

(* keep_hierarchy = "yes" *)
module Ring_Oscillator_GF180 #( parameter integer N = 3)
(    input  wire en,
    output wire RO_out );


    // --------------------------------------------------------
    // Nodos internos preservados
    // --------------------------------------------------------
    (* keep = "true" *)
    wire [N-1:0] RO_w;

    // --------------------------------------------------------
    // Primera etapa
    //
    // NAND usada como gate de habilitación
    // --------------------------------------------------------
    (* keep = "true" *)
    gf180mcu_fd_sc_mcu7t5v0__nand2_1 nand2_1_inst (
        .A1(RO_w[N-1]),
        .A2(en),
        .ZN(RO_w[0])
    );

    // --------------------------------------------------------
    // Cadena de inversores
    // --------------------------------------------------------
    genvar k;

    generate
        for (k = 1; k < N; k = k + 1) begin : GEN_RING

            (* keep = "true" *)
            Tech_Not i_stage (
                .Tech_Not_in(RO_w[k-1]),
                .Tech_Not_out(RO_w[k])
            );

        end
    endgenerate

    // --------------------------------------------------------
    // Salida del oscilador
    // --------------------------------------------------------
    assign RO_out = RO_w[N-1];

endmodule

// ------------------------------------------------------------
// Wrapper del inversor Tech_Not
//
// La jerarquía ayuda a impedir optimizaciones NO deseadas.
// ------------------------------------------------------------

(* keep_hierarchy = "yes" *)
module Tech_Not (
    input  wire Tech_Not_in,
    output wire Tech_Not_out
);

    (* keep = "true" *)
    gf180mcu_fd_sc_mcu7t5v0__inv_1 inv_1_inst (
        .I(Tech_Not_in),
        .ZN(Tech_Not_out)
    );

endmodule
