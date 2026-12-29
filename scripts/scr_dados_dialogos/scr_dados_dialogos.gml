// =====================================================================
//  scr_dados_dialogos  —  árvores de diálogo
//
//  Cada árvore começa no nó "inicio". Um nó pode ter:
//    fala         : texto (ou function que devolve texto, para falas dinâmicas)
//    quem         : quem fala neste nó: "narrador", "heroi", "grupo1" (1º companheiro)
//                   ou o id de um companheiro ("lyra", "bram", "mira", "kimi")
//    opcoes       : lista de escolhas, cada uma com:
//                     texto       (string ou function)
//                     ir          (próximo nó; "fim" fecha)
//                     se          (function: a opção só aparece se der true)
//                     acao        (function executada ao escolher)
//                     reputacao   (número: + positivo, 0 neutro, - negativo -> mostra emote)
//                     aprovacao   ({ lyra: 5, bram: -3 } ou function que devolve isso)
//    ir           : próximo nó quando não há opções
//    acao         : function executada ao entrar no nó
//    combate      : lista de inimigos (a luta começa quando o diálogo fecha)
//    flag_vitoria : flag marcada se o grupo vencer essa luta
// =====================================================================

// Preço da poção do guarda depende da reputação
function preco_pocao() { return rep_boa() ? 7 : 10; }

// Fala de cumprimento que muda com a reputação (5 níveis: odiado..herói)
function fala_por_reputacao(_odiado, _malvisto, _neutro, _respeitado, _heroi) {
    var _f = [_odiado, _malvisto, _neutro, _respeitado, _heroi];
    return _f[reputacao_indice()];
}

// Cumprimento do companheiro no acampamento (muda com o laço)
function fala_por_laco(_id, _frio, _neutro, _amigo, _proximo) {
    var _i = laco_indice(aprovacao(_id));
    if (_i <= 1) return _frio;
    if (_i == 2) return _neutro;
    if (_i == 3) return _amigo;
    return _proximo;
}

// Reação do companheiro ao que aconteceu com o bandido
function fala_reacao_bandido(_derrotado, _pago, _acordo, _nada) {
    if (flag("bandido_acordo"))    return _acordo;
    if (flag("bandido_derrotado")) return _derrotado;
    if (flag("bandido_pago"))      return _pago;
    return _nada;
}

function dados_dialogos() {
    global.dialogos = {

        // =============================================================
        //  BORIN, O FERREIRO (anão) — reage à reputação
        // =============================================================
        ferreiro: {
            inicio: {
                fala: function() {
                    if (!flag("ganhou_espada") && global.reputacao > -10 && global.reputacao < 10) {
                        return "Hah! Um rosto novo na minha forja. Sou Borin, filho de Durgan. O que te traz aqui?";
                    }
                    return fala_por_reputacao(
                        "Você de novo... Fale rápido e saia da minha forja.",
                        "Hm. Ouvi umas histórias sobre você. Não gosto de encrenca na minha bigorna.",
                        "De volta à forja? O que precisa?",
                        "Bem-vindo de volta! O povo anda falando bem de você.",
                        "Ora, se não é o herói de Pedra-Funda! Minha forja é sua casa, amigo.");
                },
                opcoes: [
                    { texto: "Preciso de uma arma.", ir: "arma",        se: function() { return !flag("ganhou_espada") && !rep_ruim(); } },
                    { texto: "Preciso de uma arma.", ir: "arma_negada", se: function() { return !flag("ganhou_espada") && rep_ruim(); } },
                    { texto: "Ouvi dizer que você ajuda os amigos da vila.", ir: "presente",
                      se: function() { return rep_boa() && !flag("borin_presente"); } },
                    { texto: "Quem é você?", ir: "quem" },
                    { texto: "Alguma notícia da estrada?", ir: "estrada" },
                    { texto: "Até mais.", ir: "fim" }
                ]
            },
            arma: {
                fala: "Tome esta espada de ferro, ainda tem cheiro de brasa. Equipe no menu de equipamento.",
                acao: function() { inv_adicionar("espada_ferro"); flag_set("ganhou_espada"); },
                opcoes: [
                    { texto: "Obrigado, Borin. Vou usá-la para proteger a vila.", ir: "arma_bom",
                      reputacao: 5, aprovacao: { bram: 3, lyra: 2 } },
                    { texto: "Só isso? Achei que um anão faria coisa melhor.", ir: "arma_ruim",
                      reputacao: -5, aprovacao: { bram: -5, mira: 2 } },
                    { texto: "Certo.", ir: "inicio", reputacao: 0 }
                ]
            },
            arma_bom:  { fala: "Hah! É assim que se fala. Volte inteiro, entendeu?", ir: "inicio" },
            arma_ruim: { fala: "Hmpf. Ingratidão é pior que ferrugem. Some da minha frente.", ir: "fim" },
            arma_negada: {
                fala: "Arma? Para você? Ouvi o que andou aprontando por aí. Só vendo: 10 moedas.",
                opcoes: [
                    { texto: "Pago. (10 ouro)", ir: "arma_paga", se: function() { return global.ouro >= 10; } },
                    { texto: "Esquece.", ir: "fim" }
                ]
            },
            arma_paga: {
                fala: "Negócio é negócio. Agora some.",
                acao: function() { global.ouro -= 10; inv_adicionar("espada_ferro"); flag_set("ganhou_espada"); },
                ir: "fim"
            },
            presente: {
                fala: "O povo só fala bem de você. Tome estas poções, por conta da casa.",
                acao: function() { inv_adicionar("pocao_vida", 2); flag_set("borin_presente"); },
                ir: "inicio"
            },
            quem: {
                fala: "Martelo ferro desde antes do seu avô nascer. Anões vivem muito, e eu trabalho mais ainda.",
                ir: "inicio"
            },
            estrada: {
                fala: function() {
                    if (flag("bandido_derrotado")) return "A estrada leste está livre graças a você. Os mercadores já voltaram!";
                    if (flag("bandido_acordo"))    return "Dizem que o bandido agora rouba com mais confiança. Alguém deve estar protegendo ele...";
                    return "Tem um bandido rondando a saída leste. Se for por lá, vá preparado.";
                },
                ir: "inicio"
            }
        },

        // =============================================================
        //  GUARDA DA VILA — reage à reputação (preço e se vende ou não)
        // =============================================================
        guarda: {
            inicio: {
                fala: function() {
                    return fala_por_reputacao(
                        "Mais um passo e eu te prendo. Estou de olho em você.",
                        "Hmph. Você de novo. Nada de confusão, entendeu?",
                        "Alto lá, viajante. Vejo que carrega " + string(global.ouro) + " moedas. Nada de confusão aqui.",
                        "Bom dia, viajante! Ouvi boas coisas sobre você.",
                        "Salve, herói! A vila dorme tranquila graças a você.");
                },
                opcoes: [
                    { texto: function() { return "Tem algo para vender? (" + string(preco_pocao()) + " ouro)"; }, ir: "compra",
                      se: function() { return !rep_ruim() && global.ouro >= preco_pocao(); } },
                    { texto: "Tem algo para vender?", ir: "compra_negada", se: function() { return rep_ruim(); } },
                    { texto: "Tem um bandido assustando quem passa pela estrada leste.", ir: "avisar",
                      se: function() { return !flag("avisou_guarda") && !flag_alguma("bandido_derrotado|bandido_pago|bandido_acordo"); },
                      reputacao: 5, aprovacao: { lyra: 2, bram: 3, mira: -3 } },
                    { texto: "Vigiar essa vila deve ser um tédio, hein?", ir: "zombar",
                      se: function() { return !flag("zombou_guarda"); },
                      reputacao: -5, aprovacao: { mira: 3, bram: -2 } },
                    { texto: "Tchau.", ir: "fim" }
                ]
            },
            compra: {
                fala: function() { return rep_boa() ? "Para você, desconto de amigo. Tome a poção." : "Uma poção de vida. Não conte ao capitão."; },
                acao: function() { global.ouro -= preco_pocao(); inv_adicionar("pocao_vida"); },
                ir: "fim"
            },
            compra_negada: { fala: "Não vendo nada para gente da sua laia. Circulando.", ir: "fim" },
            avisar: {
                fala: "Obrigado pelo aviso. Vou dobrar a vigia no portão leste.",
                acao: function() { flag_set("avisou_guarda"); },
                ir: "inicio"
            },
            zombar: {
                fala: "...Circulando, engraçadinho.",
                acao: function() { flag_set("zombou_guarda"); },
                ir: "fim"
            }
        },

        // =============================================================
        //  BANDIDO DA ESTRADA — 3 caminhos (positivo, neutro, negativo)
        // =============================================================
        bandido: {
            inicio: {
                fala: "Ora, ora... A bolsa ou a vida!",
                opcoes: [
                    { texto: "Vem pegar! Ninguém ameaça esta vila.", ir: "luta",
                      reputacao: 10, aprovacao: { bram: 8, lyra: 3, mira: -2 } },
                    { texto: "Tome 5 moedas e me deixe passar.", ir: "pagar",
                      se: function() { return global.ouro >= 5; },
                      reputacao: 0, aprovacao: { mira: 3, bram: -8 } },
                    { texto: "Que tal uma parceria? Me dá uma parte e eu finjo que não te vi.", ir: "acordo",
                      reputacao: -15, aprovacao: { lyra: -10, bram: -10, mira: 5 } }
                ]
            },
            luta: {
                fala: "Péssima escolha. Goblin, comigo!",
                combate: ["bandido", "goblin"],
                flag_vitoria: "bandido_derrotado",
                ir: "fim"
            },
            pagar: {
                fala: "Sábia decisão. A estrada é sua... por enquanto.",
                acao: function() { global.ouro -= 5; flag_set("bandido_pago"); },
                ir: "fim"
            },
            acordo: {
                fala: "Hah! Gostei de você. Tome 10 moedas de adiantamento. A vila que se cuide.",
                acao: function() { global.ouro += 10; flag_set("bandido_acordo"); },
                ir: "fim"
            }
        },

        // =============================================================
        //  RECRUTAMENTO — companheiros encontrados na vila
        // =============================================================
        mira_vila: {
            inicio: {
                fala: function() {
                    if (!flag("conheceu_mira")) return "Psiu! Você aí, com cara de aventureiro. Tem uma moeda pra uma pobre halfling?";
                    return "De volta, grandão? Mudou de ideia sobre levar uma halfling talentosa na viagem?";
                },
                acao: function() { flag_set("conheceu_mira"); },
                opcoes: [
                    { texto: "Tome 3 moedas.", ir: "moeda",
                      se: function() { return global.ouro >= 3 && !flag("mira_respondida"); },
                      acao: function() { global.ouro -= 3; flag_set("mira_respondida"); },
                      reputacao: 5, aprovacao: { lyra: 5 } },
                    { texto: "Não dou esmola para preguiçoso.", ir: "grosso",
                      se: function() { return !flag("mira_respondida"); },
                      acao: function() { flag_set("mira_respondida"); },
                      reputacao: -5, aprovacao: { lyra: -5 } },
                    { texto: "Quer viajar com a gente?", ir: "convite" },
                    { texto: "Até mais.", ir: "fim" }
                ]
            },
            moeda:  { fala: "Que gentil! Sabe, já estou gostando de você.", acao: function() { global.aprovacao.mira = 10; }, ir: "inicio" },
            grosso: { fala: "Grosso. Mas pelo menos é sincero. Gosto de gente sincera... às vezes.", ir: "inicio" },
            convite: {
                fala: "Viajar? Com comida garantida e briga de vez em quando? ...Por que não. Mas fico com metade do que eu achar!",
                opcoes: [
                    { texto: "Combinado. Bem-vinda ao grupo, Mira.", ir: "fim",
                      acao: function() { companheiro_recrutar("mira"); } },
                    { texto: "Metade? Esquece.", ir: "fim" }
                ]
            }
        },

        lyra_vila: {
            inicio: {
                fala: "Saudações. Sou Lyra, estudiosa da Torre de Cristal. Procuro ruínas antigas a leste... mas a estrada não é segura para quem viaja só.",
                opcoes: [
                    { texto: "Viaje conosco. Também vamos para o leste.", ir: "fim",
                      acao: function() { companheiro_recrutar("lyra"); } },
                    { texto: "Boa sorte com isso.", ir: "fim" }
                ]
            }
        },

        bram_vila: {
            inicio: {
                fala: "Bram, filho de Brok. Fui expulso da guarda da montanha por dizer a verdade ao capitão errado. Procuro uma causa digna do meu machado.",
                opcoes: [
                    { texto: "Junte-se a nós. Precisamos de alguém como você.", ir: "fim",
                      acao: function() { companheiro_recrutar("bram"); } },
                    { texto: "Talvez outra hora.", ir: "fim" }
                ]
            }
        },

        // =============================================================
        //  ACAMPAMENTO — introdução (só na primeira visita)
        // =============================================================
        camp_intro: {
            inicio: {
                quem: "narrador",
                fala: "A noite cai sobre a floresta. Longe da estrada, o grupo encontra uma clareira escondida entre os pinheiros.",
                ir: "n2"
            },
            n2: {
                quem: "grupo1",
                fala: "Aqui está bom. Ninguém vai nos achar entre essas árvores. Deixa que eu acendo o fogo.",
                ir: "n3"
            },
            n3: {
                quem: "narrador",
                fala: "As chamas crescem e espantam o frio. Pela primeira vez desde a partida, há silêncio... e um pouco de paz.",
                ir: "n4"
            },
            n4: {
                quem: "grupo1",
                fala: "Sabe... a gente mal se conhece. Se vamos dividir a estrada, deveríamos dividir as histórias também.",
                opcoes: [
                    { texto: "Concordo. Quero saber mais sobre você.", ir: "n5",
                      aprovacao: function() { var _s = {}; _s[$ global.grupo[1].comp] = 5; return _s; } },
                    { texto: "Desde que ninguém me atrase, tudo bem.", ir: "n5",
                      aprovacao: function() { var _s = {}; _s[$ global.grupo[1].comp] = -3; return _s; } },
                    { texto: "Vamos ver como as coisas andam.", ir: "n5" }
                ]
            },
            n5: {
                quem: "narrador",
                fala: "Este é o acampamento. Aqui você conversa com seus companheiros e fortalece os laços do grupo. A fogueira deixa todos descansarem e recuperarem as forças. Para voltar à aventura, use a trilha ao sul ou o menu de pausa.",
                acao: function() { flag_set("camp_intro"); },
                ir: "fim"
            }
        },

        fogueira: {
            inicio: {
                quem: "narrador",
                fala: "O fogo estala baixinho. O grupo pode descansar aqui até o amanhecer.",
                opcoes: [
                    { texto: "Descansar (recupera a vida e o Vigor do grupo)", ir: "descansou", acao: function() { grupo_descansar(); } },
                    { texto: "Trocar quem vai comigo.", ir: "grupo", se: function() { return array_length(grupo_todos()) > 1; } },   // <<< NOVO (nó criado em troca_montar)
                    { texto: "Ficar mais um pouco acordado.", ir: "fim" }
                ]
            },
            descansou: {
                quem: "narrador",
                fala: "Vocês dormem ao redor das brasas. A manhã chega com cheiro de fumaça e pinho.",
                ir: "fim"
            }
        },

        trilha: {
            inicio: {
                quem: "narrador",
                fala: "A trilha leva de volta à estrada.",
                opcoes: [
                    { texto: "Voltar à aventura", ir: "fim", acao: function() { acampamento_sair(); } },
                    { texto: "Ficar no acampamento", ir: "fim" }
                ]
            }
        },

        // =============================================================
        //  PLACAS DE ESTRADA   // <<< NOVO
        //  Na sala, a placa escolhe o texto pelo Creation Code: dialogo_id = "placa_leste";
        // =============================================================
        placa_leste:   { inicio: { quem: "narrador", fala: "LESTE: vila de Campo-Claro. Siga a estrada.", ir: "fim" } },
        placa_oeste:   { inicio: { quem: "narrador", fala: "OESTE: vila de Pedra-Funda. LESTE: praça de Campo-Claro.", ir: "fim" } },
        placa_fechada: { inicio: { quem: "narrador", fala: "ESTRADA FECHADA. Um deslizamento cobriu o caminho. Volte outro dia!", ir: "fim" } },

        // =============================================================
        //  SEGUNDA VILA (rm_vila2)   // <<< NOVO
        // =============================================================
        rurik: {
            inicio: {
                fala: function() {
                    if (flag("bandido_derrotado")) return "Você é quem limpou a estrada! Entre, entre. Aqui a sua caneca nunca fica vazia.";
                    if (flag("bandido_acordo"))    return "Os mercadores continuam sendo roubados na estrada... e você chega com a bolsa cheia. Curioso, não?";
                    if (flag("bandido_pago"))      return "Pagou o pedágio do bandido, foi? Todo mundo paga. Alguém ainda precisa dar um jeito nele.";
                    return fala_por_reputacao("Conheço a sua fama. Um passo em falso e você dorme na cela.", "Estou de olho em você.",
                        "Alto! Ah, só um viajante. Bem-vindo a Campo-Claro.", "Bem-vindo! Falam bem de você por aqui.", "É uma honra receber você em Campo-Claro!");
                },
                opcoes: [
                    { texto: "O que tem para ver por aqui?", ir: "vila" },
                    { texto: "E a estrada para o leste?", ir: "estrada" },
                    { texto: "Bom trabalho aí.", ir: "fim" }
                ]
            },
            vila:    { fala: "A praça, a feira do Nilo e o jardim da Sálvia. Não é muito, mas é tudo nosso.", ir: "inicio" },
            estrada: { fala: "Fechada. Desceu meio morro em cima dela. Até limparem, ninguém passa.", ir: "inicio" }
        },

        nilo: {
            inicio: {
                fala: "Freguês! Que alegria! Que pena! Minha carroça ainda não chegou e a barraca está vazia.",
                opcoes: [
                    { texto: "O que você vai vender?", ir: "vender" },
                    { texto: "Eu volto depois.", ir: "fim" }
                ]
            },
            vender: { fala: "De tudo! Poções, lâminas, chapéus... Guarde as suas moedas, elas vão ter para onde ir.", ir: "fim" }
        },

        salvia: {
            inicio: {
                fala: "Cuidado com os canteiros, por favor. Cada flor dessas demora uma estação para abrir.",
                opcoes: [
                    { texto: "São lindas. Posso ajudar a regar?", ir: "ajudar", se: function() { return !flag("salvia_ajudou"); },
                      reputacao: 5, aprovacao: { lyra: 4, kimi: 2 } },
                    { texto: "Para que servem essas flores?", ir: "flores" },
                    { texto: "Até mais.", ir: "fim" }
                ]
            },
            ajudar: {
                fala: "Que gentileza! Tome, uma poção feita com as flores do ano passado.",
                acao: function() { flag_set("salvia_ajudou"); inv_adicionar("pocao_vida"); },
                ir: "inicio"
            },
            flores: { fala: "As vermelhas fecham feridas, as amarelas baixam a febre. As brancas... só são bonitas. Isso também serve.", ir: "inicio" }
        },

        brasa: {
            inicio: {
                fala: "Oi! Você é de fora, né? Dá para ver pela bota suja.",
                opcoes: [
                    { texto: "Alguma novidade na vila?", ir: "novidade" },
                    { texto: "Você sempre fica perto do poço?", ir: "poco" },
                    { texto: "Tchau!", ir: "fim" }
                ]
            },
            // prepara a chegada da Kimi, que vai morar aqui
            novidade: { fala: "Tem uma mulher de cabelo preto que vive contando piada sozinha. Dizem que ela lutava num coliseu!", ir: "inicio" },
            poco:     { fala: "É o melhor lugar! Todo mundo vem buscar água, então eu fico sabendo de tudo primeiro.", ir: "inicio" }
        },

        // =============================================================
        //  LYRA — elfa estudiosa (gosta de compaixão e conhecimento)
        // =============================================================
        camp_lyra: {
            inicio: {
                fala: function() { return fala_por_laco("lyra",
                    "...O que você quer?",
                    "Olá. Precisa de alguma coisa?",
                    "Ah, é você. Senta aqui, o fogo está bom.",
                    "Estava torcendo para você vir conversar."); },
                opcoes: [
                    { texto: "Como você está?", ir: "papo", se: function() { return !flag("papo_lyra"); } },
                    { texto: "Me conte sobre você.", ir: "hist1", se: function() { return !flag("lyra_hist1"); } },
                    { texto: "[Laço] Você parece carregar algo pesado.", ir: "hist2",
                      se: function() { return flag("lyra_hist1") && !flag("lyra_hist2") && aprovacao("lyra") >= 20; } },
                    { texto: "[Laço profundo] O que você vê quando olha as estrelas?", ir: "hist3",
                      se: function() { return flag("lyra_hist2") && !flag("lyra_hist3") && aprovacao("lyra") >= 45; } },
                    { texto: "Boa noite, Lyra.", ir: "fim" }
                ]
            },
            papo: {
                fala: function() { return fala_reacao_bandido(
                    "Você enfrentou aquele bandido sem hesitar. Corajoso... e um pouco imprudente.",
                    "Pagar o bandido evitou uma luta. Às vezes, a paz custa algumas moedas.",
                    "Ainda penso naquele acordo com o bandido. Não foi certo, e você sabe disso.",
                    "Cansada, mas bem. Essa estrada tem muito a ensinar."); },
                acao: function() { flag_set("papo_lyra"); },
                opcoes: [
                    { texto: "Fico feliz que esteja aqui.", ir: "inicio", aprovacao: { lyra: 2 } },
                    { texto: "Hm.", ir: "inicio" }
                ]
            },
            hist1: {
                fala: "Nasci na Torre de Cristal, entre livros que ninguém lia. Saí porque cansei de ler sobre o mundo sem vê-lo.",
                opcoes: [
                    { texto: "Parece que você fez a escolha certa.", ir: "hist1_fim", aprovacao: { lyra: 5 } },
                    { texto: "Livros não salvam ninguém na estrada.", ir: "hist1_fim", aprovacao: { lyra: -3 } }
                ]
            },
            hist1_fim: { fala: "Talvez. Mas cada página me trouxe até aqui.", acao: function() { flag_set("lyra_hist1"); }, ir: "inicio" },
            hist2: {
                fala: "Minha irmã, Elara, sumiu perto das ruínas do leste. Os mestres da Torre mandaram eu esquecer. Eu não consigo.",
                opcoes: [
                    { texto: "Vamos encontrá-la. Juntos.", ir: "hist2_bom", aprovacao: { lyra: 8 } },
                    { texto: "Talvez seus mestres tenham razão.", ir: "hist2_ruim", aprovacao: { lyra: -6 } }
                ]
            },
            hist2_bom: {
                fala: "...Obrigada. Não sabia o quanto precisava ouvir isso.",
                acao: function() { flag_set("lyra_hist2"); laco_recompensa("lyra", "magia", 1); },
                ir: "inicio"
            },
            hist2_ruim: { fala: "Talvez. Mas eu não vou desistir dela.", acao: function() { flag_set("lyra_hist2"); }, ir: "inicio" },
            hist3: {
                fala: "Quando éramos crianças, Elara e eu olhávamos as estrelas do alto da Torre. Ela dizia que cada uma era uma porta. Hoje... é você que eu quero ao meu lado quando atravessarmos a próxima.",
                opcoes: [
                    { texto: "Estarei lá. Sempre.", ir: "hist3_fim", aprovacao: { lyra: 10 } },
                    { texto: "Vamos com calma.", ir: "hist3_fim" }
                ]
            },
            hist3_fim: {
                fala: "Então está combinado. Uma porta de cada vez.",
                acao: function() { flag_set("lyra_hist3"); laco_recompensa("lyra", "magia", 2); },
                ir: "inicio"
            }
        },

        // =============================================================
        //  BRAM — anão guerreiro (gosta de honra e coragem)
        // =============================================================
        camp_bram: {
            inicio: {
                fala: function() { return fala_por_laco("bram",
                    "Hmpf. Fala logo.",
                    "Precisa de algo? Estou afiando o machado.",
                    "Puxe um tronco, companheiro. A cerveja acabou, mas a conversa não.",
                    "Hah! Meu amigo favorito. Senta, senta!"); },
                opcoes: [
                    { texto: "Como você está?", ir: "papo", se: function() { return !flag("papo_bram"); } },
                    { texto: "Por que foi expulso da guarda?", ir: "hist1", se: function() { return !flag("bram_hist1"); } },
                    { texto: "[Laço] Você ainda pensa em voltar para a montanha?", ir: "hist2",
                      se: function() { return flag("bram_hist1") && !flag("bram_hist2") && aprovacao("bram") >= 20; } },
                    { texto: "[Laço profundo] O que significa honra para você?", ir: "hist3",
                      se: function() { return flag("bram_hist2") && !flag("bram_hist3") && aprovacao("bram") >= 45; } },
                    { texto: "Boa noite, Bram.", ir: "fim" }
                ]
            },
            papo: {
                fala: function() { return fala_reacao_bandido(
                    "Aquele bandido aprendeu a lição! É assim que se resolve as coisas: de frente.",
                    "Pagar um ladrão... Me embrulha o estômago até agora.",
                    "Fazer acordo com bandido. Se meu pai visse isso, cuspiria no chão.",
                    "Os pés doem, o machado está afiado. Um dia bom para um anão."); },
                acao: function() { flag_set("papo_bram"); },
                opcoes: [
                    { texto: "Você é um bom companheiro, Bram.", ir: "inicio", aprovacao: { bram: 2 } },
                    { texto: "Menos conversa, mais descanso.", ir: "inicio" }
                ]
            },
            hist1: {
                fala: "Meu capitão vendia armas para os orcs das cavernas. Eu contei ao conselho. O conselho preferiu acreditar nele.",
                opcoes: [
                    { texto: "Você fez o certo, mesmo pagando o preço.", ir: "hist1_fim", aprovacao: { bram: 5 } },
                    { texto: "Às vezes é melhor ficar calado.", ir: "hist1_fim", aprovacao: { bram: -5 } }
                ]
            },
            hist1_fim: { fala: "Calado eu não sei ficar. Por isso estou aqui.", acao: function() { flag_set("bram_hist1"); }, ir: "inicio" },
            hist2: {
                fala: "Todo dia. Quero provar que eu estava certo e limpar o nome da minha família. Mas sozinho... ninguém vai me ouvir.",
                opcoes: [
                    { texto: "Então não vai estar sozinho. Vamos juntos à montanha.", ir: "hist2_bom", aprovacao: { bram: 8 } },
                    { texto: "O passado ficou para trás, Bram.", ir: "hist2_ruim", aprovacao: { bram: -6 } }
                ]
            },
            hist2_bom: {
                fala: "...Por Brok e por todos os meus ancestrais. Você tem minha lealdade.",
                acao: function() { flag_set("bram_hist2"); laco_recompensa("bram", "defesa", 1); },
                ir: "inicio"
            },
            hist2_ruim: { fala: "Para você, talvez. Para um anão, o passado é pedra: não some.", acao: function() { flag_set("bram_hist2"); }, ir: "inicio" },
            hist3: {
                fala: "Honra é ficar de pé quando todos mandam você ajoelhar. Eu achava que precisava de um conselho para isso. Agora sei que só preciso de quem está ao meu lado.",
                opcoes: [
                    { texto: "E eu vou estar ao seu lado.", ir: "hist3_fim", aprovacao: { bram: 10 } },
                    { texto: "Bonitas palavras.", ir: "hist3_fim" }
                ]
            },
            hist3_fim: {
                fala: "Hah! Então que venham os orcs, os capitães e o mundo inteiro.",
                acao: function() { flag_set("bram_hist3"); laco_recompensa("bram", "ataque", 2); },
                ir: "inicio"
            }
        },

        // =============================================================
        //  MIRA — halfling ladina (gosta de esperteza e liberdade)
        // =============================================================
        camp_mira: {
            inicio: {
                fala: function() { return fala_por_laco("mira",
                    "Olha só quem veio. Vai me dar sermão também?",
                    "E aí? Contando as moedas que eu não roubei?",
                    "Chega mais! Separei a melhor batata assada pra você. Quase.",
                    "Ei, você! Senti sua falta. Não conta pra ninguém."); },
                opcoes: [
                    { texto: "Como você está?", ir: "papo", se: function() { return !flag("papo_mira"); } },
                    { texto: "De onde você vem, Mira?", ir: "hist1", se: function() { return !flag("mira_hist1"); } },
                    { texto: "[Laço] Você vive olhando por cima do ombro. Por quê?", ir: "hist2",
                      se: function() { return flag("mira_hist1") && !flag("mira_hist2") && aprovacao("mira") >= 20; } },
                    { texto: "[Laço profundo] O que liberdade significa para você?", ir: "hist3",
                      se: function() { return flag("mira_hist2") && !flag("mira_hist3") && aprovacao("mira") >= 45; } },
                    { texto: "Boa noite, Mira.", ir: "fim" }
                ]
            },
            papo: {
                fala: function() { return fala_reacao_bandido(
                    "Você deu uma surra naquele bandido! Bonito... mas dava pra ter pegado a bolsa dele antes.",
                    "Pagar foi esperto. Briga cansa, moeda volta.",
                    "Uma parceria com o bandido? Hah! Finalmente alguém com visão de negócio.",
                    "Ótima! Achei duas moedas e uma colher de prata. Não pergunta de onde."); },
                acao: function() { flag_set("papo_mira"); },
                opcoes: [
                    { texto: "Devolve a colher, Mira.", ir: "inicio", aprovacao: { mira: -2, lyra: 2 } },
                    { texto: "Bela colher.", ir: "inicio", aprovacao: { mira: 2 } }
                ]
            },
            hist1: {
                fala: "De Porto Sombrio. Cresci nos becos, aprendendo que quem não pega primeiro, fica sem nada.",
                opcoes: [
                    { texto: "Você sobreviveu. Isso é o que importa.", ir: "hist1_fim", aprovacao: { mira: 5 } },
                    { texto: "Roubar continua sendo errado.", ir: "hist1_fim", aprovacao: { mira: -4, lyra: 2 } }
                ]
            },
            hist1_fim: { fala: "É... sobrevivi. Ainda estou tentando descobrir pra quê.", acao: function() { flag_set("mira_hist1"); }, ir: "inicio" },
            hist2: {
                fala: "A guilda das Mãos Leves. Eu fugi devendo... bastante. Eles não esquecem dívida, e eu não sei ficar parada.",
                opcoes: [
                    { texto: "Se eles vierem, vão ter que passar por mim.", ir: "hist2_bom", aprovacao: { mira: 8, bram: 2 } },
                    { texto: "Talvez você devesse pagar o que deve.", ir: "hist2_ruim", aprovacao: { mira: -6 } }
                ]
            },
            hist2_bom: {
                fala: "...Ninguém nunca disse isso pra mim. Tá, para. Vou chorar e isso é péssimo pra minha reputação.",
                acao: function() { flag_set("mira_hist2"); laco_recompensa("mira", "agilidade", 1); },
                ir: "inicio"
            },
            hist2_ruim: { fala: "Fácil falar quando não é a sua cabeça a prêmio.", acao: function() { flag_set("mira_hist2"); }, ir: "inicio" },
            hist3: {
                fala: "Liberdade era nunca precisar de ninguém. Agora... acho que é poder escolher com quem eu quero estar. E eu escolhi vocês. Escolhi você.",
                opcoes: [
                    { texto: "E eu escolho você também, Mira.", ir: "hist3_fim", aprovacao: { mira: 10 } },
                    { texto: "Fico feliz que esteja no grupo.", ir: "hist3_fim", aprovacao: { mira: 3 } }
                ]
            },
            hist3_fim: {
                fala: "Pronto, tá decidido. Agora me passa essa batata antes que eu fique sentimental de novo.",
                acao: function() { flag_set("mira_hist3"); laco_recompensa("mira", "agilidade", 2); },
                ir: "inicio"
            }
        },

        // =============================================================
        //  KIMI — humana assassina (gosta de companheirismo e piadas)   // <<< NOVO
        // =============================================================
        camp_kimi: {
            inicio: {
                fala: function() { return fala_por_laco("kimi",
                    "Ah. Você. Nem piada eu tenho para isso.",
                    "Opa! Senta aí. O tronco é duro, mas a companhia compensa.",
                    "Finalmente! Eu já estava contando piada para a fogueira. Ela não ri.",
                    "Minha pessoa favorita! Não conta para os outros. Mentira, conta sim."); },
                opcoes: [
                    { texto: "Como você está?", ir: "papo", se: function() { return !flag("papo_kimi"); } },
                    { texto: "Como era a vida no coliseu?", ir: "hist1", se: function() { return !flag("kimi_hist1"); } },
                    { texto: "[Laço] Por que você foi embora de lá?", ir: "hist2",
                      se: function() { return flag("kimi_hist1") && !flag("kimi_hist2") && aprovacao("kimi") >= 20; } },
                    { texto: "[Laço profundo] Você faz piada quando está triste, não é?", ir: "hist3",
                      se: function() { return flag("kimi_hist2") && !flag("kimi_hist3") && aprovacao("kimi") >= 45; } },
                    { texto: "Boa noite, Kimi.", ir: "fim" }
                ]
            },
            papo: {
                fala: "Bem! Fiz um plano para amanhã. Tem três etapas: acordar, vencer e comer. A terceira é a mais importante.",
                acao: function() { flag_set("papo_kimi"); },
                opcoes: [
                    { texto: "Melhor plano que já ouvi.", ir: "inicio", aprovacao: { kimi: 2 } },
                    { texto: "Isso não é um plano.", ir: "inicio" }
                ]
            },
            hist1: {
                fala: "Dez anos de arena e nunca perdi! Bom... perdi a paciência, duas botas e um dente. Mas luta, nenhuma.",
                opcoes: [
                    { texto: "E o dente, já achou?", ir: "hist1_fim", aprovacao: { kimi: 5 } },
                    { texto: "Lutar por aplauso é coisa de tolo.", ir: "hist1_fim", aprovacao: { kimi: -4 } }
                ]
            },
            hist1_fim: { fala: "Hah! O segredo nunca foi a força. É olhar o adversário e saber onde ele vai pisar antes dele.", acao: function() { flag_set("kimi_hist1"); }, ir: "inicio" },
            hist2: {
                fala: "Lá, todo amigo podia ser a próxima luta. Um dia sortearam a Yara, que dividia o pão comigo. Eu larguei a adaga e saí andando. Ninguém veio atrás.",
                opcoes: [
                    { texto: "Aqui ninguém vai sortear você contra nós.", ir: "hist2_bom", aprovacao: { kimi: 8 } },
                    { texto: "Você abandonou a luta, então.", ir: "hist2_ruim", aprovacao: { kimi: -6 } }
                ]
            },
            hist2_bom: {
                fala: "...Olha só, fiquei sem piada. Aproveita, isso é raro.",
                acao: function() { flag_set("kimi_hist2"); laco_recompensa("kimi", "agilidade", 1); },
                ir: "inicio"
            },
            hist2_ruim: { fala: "A luta, sim. A Yara, nunca.", acao: function() { flag_set("kimi_hist2"); }, ir: "inicio" },
            hist3: {
                fala: "Pegou no pulo. É que o silêncio me lembra a cela da arena. Se alguém ri, eu sei que não estou sozinha.",
                opcoes: [
                    { texto: "Pode ficar em silêncio. Eu continuo aqui.", ir: "hist3_fim", aprovacao: { kimi: 10 } },
                    { texto: "Então conta mais uma.", ir: "hist3_fim", aprovacao: { kimi: 6 } }
                ]
            },
            hist3_fim: {
                fala: "Tá bom. Só hoje. Amanhã eu volto com as piadas, e elas vão ser piores.",
                acao: function() { flag_set("kimi_hist3"); laco_recompensa("kimi", "ataque", 2); },
                ir: "inicio"
            }
        }
    };
}
