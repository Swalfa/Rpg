/// obj_jogo — Begin Step
input_atualizar();   // lê o controle (Xbox/PlayStation) antes de todo mundo

// Detecta se o mouse se mexeu (o hover só muda a seleção quando o mouse anda,
// assim o mouse parado não atrapalha quem usa o teclado)
var _mx = device_mouse_x_to_gui(0);
var _my = device_mouse_y_to_gui(0);
global.mouse_moveu = (abs(_mx - mouse_ult_x) > 0.5 || abs(_my - mouse_ult_y) > 0.5);
mouse_ult_x = _mx;
mouse_ult_y = _my;
if (global.mouse_moveu) global.usando_controle = false;

global.cursor_hover = false;   // os menus marcam true de novo se o mouse estiver sobre algo clicável
if (global.mouse_moveu || mouse_check_button(mb_any)) global.cursor_parado = 0;
else global.cursor_parado++;
