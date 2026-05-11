module hazard_detection_unit (
    input [2:0] rs_ID,       // Şu an çözülen komutun kaynakları
    input [2:0] rt_ID,
    
    input [2:0] rt_EX,       // Bir önceki komutun hedefi (Load nereye yapıyor?)
    input mem_read_EX,       // Bir önceki komut LW mi?
    
    output reg stall         // Sistemi durdurma sinyali
);

    always @(*) begin
        stall = 0; // Varsayılan: Her şey yolunda
        
        // Eğer bir önceki komut LW ise (mem_read_EX == 1) VE
        // Yüklenen adres (rt_EX), şimdiki komutun kaynaklarından (rs_ID veya rt_ID) biriyse:
        if (mem_read_EX && ((rt_EX == rs_ID) || (rt_EX == rt_ID))) begin
            stall = 1; // TEHLİKE! Durdur.
        end
    end

endmodule