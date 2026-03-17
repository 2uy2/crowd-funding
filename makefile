-include .env

deploy-anvil:;
	forge script script/DeployCrowdfunding.s.sol --rpc-url http://127.0.0.1:8545 --account quytran-anvil --broadcast

fund-to-crowdfunding-anvil:;
	forge script script/Interactions.s.sol:FundCrowdfunding --rpc-url http://127.0.0.1:8545 --account quytran-anvil --broadcast
fork-test:;
	forge test --fork-url ${SEPOLIA_RPC_URL} -vvvv