# Zapret2 [z2] module
## Structure
`default.nix` - main module file, imports newest zapret2 module definition and package. <br/>
`patch.nix` - patch that fixes udpPorts being only a list of ports [standard nfqws2 proceeds list of ports or port ranges ("50000-65353")]. i tested it, it makes correct nft entries with list of port + port ranges. <br/>
`./files` - hostlists, used by profiles only, you can copy them or make your own. <br/>
`./profiles` - directory with speciefic profiles, these you can use as example.
## How to setup
Currently there's no other option other than running default `blockcheck2.sh` script from official repo. maybe i'll leave here a nix-shell script later.