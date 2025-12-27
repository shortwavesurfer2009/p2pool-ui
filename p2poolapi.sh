#/bin/bash
miner="459hQmByGGyZaSSV51vygKdfBkAoyVHhjTq65bUipJADN915JXZxq6fNxjbBUVzGvPMm8iXQT6TxmiZVBn5pCkhi1EiXA5p"
APIRoot="https://nano.p2pool.observer/api"
#
#Get Pool Info from API
PoolInfo=$(curl --silent -H "User-Agent: p2pool-ui (+https://github.com/shortwavesurfer2009/p2pool-ui)" "$APIRoot/pool_info")
MoneroVersion=$(echo $PoolInfo |jq -r '.versions | "Monero: \(.monero.version) released " + if (now-.monero.timestamp-86400) < 0 then "\((now-.monero.timestamp-86400) | strftime("000 days %H hours")) ago" else "\((now-.monero.timestamp-86400) | strftime("%j days %H hours")) ago" end')
P2PoolVersion=$(echo $PoolInfo |jq -r '.versions | "P2Pool: \(.p2pool.version) released " + if (now-.p2pool.timestamp-86400) < 0 then "\((now-.p2pool.timestamp-86400) | strftime("000 days %H hours")) ago" else "\((now-.p2pool.timestamp-86400) | strftime("%j days %H hours")) ago" end')
#echo $PoolInfo
#
#Get Current Window Shares from API
WindowShares=$(curl --silent -H "User-Agent: p2pool-ui (+https://github.com/shortwavesurfer2009/p2pool-ui)" "$APIRoot/side_blocks_in_window/$miner")
WindowSharesCount=$(echo $WindowShares |grep -o 'main_height' |wc -l)
#WindowSharesTable=$(echo $WindowShares |jq -r '.[] | "<tr><td>\(.main_height)</td><td>\(.side_height)</td><td>" + if (now-.timestamp-86400) < 0 then "\((now-.timestamp-86400) | strftime("000:%H:%M")) ago" else "\((now-.timestamp-86400) | strftime("%j:%H:%M")) ago" end + "</td></tr>"')
#echo $WindowShares
#
#Get Day Shares from API
DayShares=$(curl --silent -H "User-Agent: p2pool-ui (+https://github.com/shortwavesurfer2009/p2pool-ui)" "$APIRoot/side_blocks_in_window/$miner?window=8300")
DaySharesCount=$(echo $DayShares |grep -o 'main_height' |wc -l)
DaySharesTable=$(echo $DayShares |jq -r '.[] | "<tr><td>\(.main_height)</td><td>\(.side_height)</td><td>" + if (now-.timestamp-86400) < 0 then "\((now-.timestamp-86400) | strftime("000:%H:%M")) ago" else "\((now-.timestamp-86400) | strftime("%j:%H:%M")) ago" end + "</td></tr>"')
#echo $DayShares
#
#Get Payouts from API
Payouts=$(curl --silent -H "User-Agent: p2pool-ui (+https://github.com/shortwavesurfer2009/p2pool-ui)" "$APIRoot/payouts/$miner?search_limit=5")
PayoutsTable=$(echo $Payouts |jq -r '.[] | "<tr><td>\(.main_height)</td><td>\(.side_height)</td><td>" + if (now-.timestamp-86400) < 0 then "\((now-.timestamp-86400) | strftime("000:%H:%M")) ago" else "\((now-.timestamp-86400) | strftime("%j:%H:%M")) ago" end + "</td></tr>"')
#
#Generate Web Page
cat <<EOF > /var/www/html/p2pool/index.html
<html>
	<head>
	<meta name="viewport" content="width=device-width, initial-scale=1">
	<meta http-equiv="refresh" content="300">
	<style>
		* {}
		body
		{
			background-color:black;
			margin:0;
		}
		.Menu
		{
			display:block;
		}
		.Menu .MenuButton
		{
			text-align:center;
		}
		.Menu a
		{
			background-color:#005577;
			color:white;
			display:block;
			font-size:18;
			margin-bottom:10px;
			padding:10px;
			text-decoration:none;
		}
		.Menu .MenuContent
		{
			background-color:#222222;
			display:none;
			position:absolute;
			text-align:center;
		}
		.Menu:active .MenuContent
		{
			display:block;
			height:100%;
			width:100%;
		}
		h1
		{
			color:white;
			text-align:center;
		}
		h2
		{
			color:white;
			margin-bottom: 1px;
			text-align:center;
		}
		p
		{
			color:white;
			text-align:center;
		}
		a
		{
			color:white;
		}
		table
		{
			background-color:#222222;
			width:100%;
		}
		th
		{
			color:white;
			padding:4px;
			text-align:center;
		}
		td
		{
			color:white;
			text-align:center;
		}
		ul
		{
			list-style-type:none;
			margin:0;
		}
	</style>
	</head>
	<body>
		<div class="Menu">
			<a class="MenuButton" href="">Menu</a>
			<div class="MenuContent">
				<a href="https://gupax.io">Gupax GUI</a>
				<a href="https://p2pool.io/#help">P2Pool Setup Help</a>
				<a href="https://p2pool.io/#faq">FAQ</a>
				<a href="https://github.com/SChernykh/p2pool">What Is P2Pool?</a>
				<a href="https://mini.p2pool.observer/api">Observer API Documentation</a>
				<a href="https://github.com/SChernykh/p2pool#how-to-mine-on-p2pool">How To Join P2Pool</a>
				<a href="https://sethforprivacy.com/guides/run-a-p2pool-node/">Monero & P2Pool Node Guide - SethForPrivacy</a>
				<a href="https://xmrvsbeast.com/p2pool/">Bonus Hashrate Raffle - XMR vs Beast</a>
				<h2>Donate</h2>
				<a href="monero:4AeEwC2Uik2Zv4uooAUWjQb2ZvcLDBmLXN4rzSn3wjBoY8EKfNkSUqeg5PxcnWTwB1b2V39PDwU9gaNE5SnxSQPYQyoQtr7?tx_description=P2Pool Observer">P2Pool Observer Development</a>
				<a href="https://github.com/SChernykh/p2pool#donations">P2Pool Development</a>
			</div>
		</div>
		<h1 class="main">P2Pool</h1>
		<p> last updated: $(date +"%A %B %d, %Y at %I:%M %p")</p>
		<p>$MoneroVersion
		<br />$P2PoolVersion</p>
		<h2>Shares Found In Last 24 Hours</h2>
		<table><tr><th>Monero Height</th><th>P2Pool Height</th><th>ddd:hh:mm ago</th></tr>$DaySharesTable</table>
		<h2>Recent Payouts</h2>
		<table><tr><th>Monero Height</th><th>P2Pool Height</th><th>ddd:hh:mm ago</th></tr>$PayoutsTable</table>
	</body>
</html>
EOF
-H "User-Agent: p2pool-ui (+https://github.com/shortwavesurfer2009/p2pool-ui)"
