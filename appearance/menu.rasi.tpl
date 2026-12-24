* {
    font: "JetBrainsMono Nerd Font 10";
    background-color: transparent;
    text-color: {{ foreground }};
    border-color: {{ border }};
    spacing: 0px;
}
window {
    location: center;
    anchor: center;
    width: 400px;
    background-color: {{ background }}f2;
    border: 2px;
    border-radius: 0px;
}
mainbox { children: [ inputbar, listview ]; padding: 12px; spacing: 8px; }
inputbar {
    children: [ prompt, entry ];
    padding: 8px 10px;
    background-color: {{ foreground }}0a;
    border: 1px;
    border-color: {{ foreground }}66;
    spacing: 10px;
}
prompt { text-color: {{ accent }}; }
entry { placeholder: "Search…"; placeholder-color: {{ foreground }}99; }
listview { lines: 9; fixed-height: false; scrollbar: false; spacing: 2px; }
element { padding: 6px 10px; spacing: 10px; border: 1px; border-color: transparent; }
element selected {
    background-color: {{ foreground }}14;
    text-color: {{ accent }};
    border-color: {{ border }}40;
}
element-icon { size: 22px; vertical-align: 0.5; }
element-text { vertical-align: 0.5; text-color: inherit; }
