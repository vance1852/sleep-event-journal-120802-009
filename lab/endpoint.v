`timescale 1ns/1ps
// 主核侧观测边沿。常开事件源无反压，停钟时仍可发生。
module event_clock_endpoint_tb;
    reg clk=0,host_clk=0,source_event=0,stopped;
    integer t,host_edges=0,source_edges=0,source_seen=0;
    always #5 clk=~clk;
    always @(posedge host_clk) begin
        host_edges=host_edges+1;
        if(source_event) source_seen=source_seen+1;
    end
    always @(posedge source_event) source_edges=source_edges+1;
    initial begin
        stopped=$test$plusargs("stopped");
        $dumpfile("out/endpoint.vcd");
        $dumpvars(0,event_clock_endpoint_tb);
        for(t=0;t<128;t=t+1) begin
            @(posedge clk);
            source_event=t%17==4;
            #1;
            if(stopped && (t>=24 && t<105)) host_clk=0;
            else host_clk=t%8>=4;
        end
        if(source_edges!=8 || (stopped && host_edges>=16)) $finish_and_return(1);
        $display("常开事件数=%0d 主核边沿=%0d 直接采到的单拍事件=%0d",
                 source_edges,host_edges,source_seen);
        $finish;
    end
endmodule
