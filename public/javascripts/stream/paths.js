var CloudPaths = {
	0: {
		start_class: "x-18y4",
		steps: {
			0: {
				from: "x-5y4",
				to: "x36y8",
				duration: 70000,
			},
			1: {
				to: "x-5y10",
				duration: 70000,
			},
			2: {
				to: "x38y12",
				duration: 70000,
			}	
		}
	},
	1: {
		start_class: "x-18y4",
		steps: {
			0: {
				from: "x-5y4",
				to: "x36y8",
				duration: 36000,
			},
			1: {
				to: "x-5y10",
				duration: 36000,
			},
			2: {
				to: "x38y12",
				duration: 36000,
			}	
		}
	},
	2: {
		start_class: "x-18y4",
		steps: {
			0: {
				from: "x-5y4",
				to: "x36y8",
				duration: 36000,
			},
			1: {
				to: "x-5y10",
				duration: 36000,
			},
			2: {
				to: "x38y12",
				duration: 36000,
			}	
		}
	}
}

var Paths = {
	// 0: {
	// 	name: "Zero",
	// 	start_class: "x-18y-18",
	// 	steps: [
	// 		{ from: "x-12y-12", to: "x4y1", duration: 12000 },
	// 		{ to: "x18y3", duration: 12000 },
	// 		{ to: "x24y5", duration: 4000 },
	// 		{ to: "x28y6", duration: 4000 },
	// 		{ to: "x41y4", duration: 6000 },
	// 		{ to: "x-18y8", duration: 18000 }
	// 	],
	// },
	// 1: {
	// 	name: "First",		
	// 	start_class: "x-18y20",
	// 	steps: [
	// 		{ from: "x-16y20", to: "x0y20", duration: 10000 },
	// 		{ to: "x18y18", duration: 10000 },
	// 		{ to: "x24y16", duration: 4000 },
	// 		{ to: "x28y14", duration: 4000 },	
	// 		{ to: "x41y16", duration: 8000 },	
	// 		{ to: "x-18y12", duration: 18000 }
	// 	]
	// },
	// 2: {
	// 	name: "Second",				
	// 	start_class: "x50y-18",
	// 	steps: [
	// 		{ from: "x42y-12", to: "x20y8", duration: 12000 },
	// 		{ to: "x18y12", duration: 2100 },
	// 		{	to: "x14y14",	duration: 4500 },
	// 		{	to: "x12y16", duration: 8200 },
	// 		{	to: "x8y18", duration: 7800 },
	// 		{	to: "x5y16", duration: 7850 },
	// 		{	to: "x-14y30", duration: 9800}
	// 	]
	// },
	0: {
		name: "Virgo",
		start_class: "x17y-18",
		steps: [
			{ from: "x17y-18", to: "x18y6", duration: 14000 },
			{ to: "x12y10", duration: 10500 },
			{ to: "x8y8", duration: 8500 },
			{ to: "x3y7", duration: 8500 },
			{ to: "x3y17", duration: 10750 },
			{ to: "x6y17", duration: 6000 },
			{ to: "x8y20", duration: 5500 },
			{ to: "x12y21", duration: 5500 },
			{ to: "x17y15" },
			{ to: "x22y12", duration: 9000 },
			{ to: "x30y9", duration: 9000 },
			{ to: "x31y4", duration: 7500 },
			{ to: "x27y2", duration: 7500 },
			{ to: "x14y-18", duration: 11000 }
		]
	},
	1: {
		name: "Ursa Major",
		start_class: "x-17y23",
		steps: [
			{ from: "x3y20", to: "x10y13" },
			{ to: "x15y19" },
			{ to: "x20y22" },
			{ to: "x28y21" },
			{ to: "x29y13" },
			{ to: "x16y14" },
			{ to: "x10y13" },
			{ to: "x1y12" },
			{ to: "x-14y-11" }
		]
	},
	2: {
		name: "Hydra",
		start_class: "x-15y8",
		steps: [
			{ from: "x1y8", to: "x7y9" },
			{ to: "x10y5" },
			{ to: "x12y8" },
			{ to: "x15y3" },
			{ to: "x16y5" },
			{ to: "x20y2" },
			{ to: "x24y0" },
			{ to: "x30y-11" }
		]
	},
	3: {
		name: "Crater",
		start_class: "x8y30",
		steps: [
			{ from: "x13y9", to: "x18y8" },
			{ to: "x9y4" },
			{ to: "x5y12" },
			{ to: "x13y9" },
			{ to: "x18y8" },
			{ to: "x22y5" },
			{ to: "x40y6" },
		]
	},
	4: {
		name: "Volans",
		start_class: "x-15y10",
		steps: [
			{ from: "x1y0", to: "x8y7" },
			{ to: "x10y12" },
			{ to: "x21y16" },
			{ to: "x21y8" },
			{ to: "x7y8" },
			{ to: "x6y1" },
			{ to: "x6y-15" }
		]
	},
	5: {
		name: "Sagittarius",
		start_class: "x-10y-10",
		steps: [
			{ from: "x4y2", to: "x5y10" },
			{ to: "x11y11" },
			{ to: "x20y9" },
			{ to: "x26y5" },
			{ to: "x23y16" },
			{ to: "x23y21" },
			{ to: "x26y24" },
			{ to: "x30y30" }
		]
	},
	6: {
		name: "Capricornus",
		start_class: "x28y-10",
		steps: [
			{ from: "x24y2", to: "x23y3" },
			{ to: "x21y14" },
			{ to: "x17y16" },
			{ to: "x9y9" },
			{ to: "x7y2" },
			{ to: "x10y3" },
			{ to: "x15y4" },
			{ to: "x23y3" },
			{ to: "x24y2" },
			{ to: "x28y-10" }
		]
	},
	7: {
		name: "Dragon",
		start_class: "x31y-10",
		steps: [
			{ from: "x31y1", to: "x29y8" },
			{ to: "x25y14" },
			{ to: "x20y19" },
			{ to: "x16y20" },
			{ to: "x10y12" },
			{ to: "x7y4" },
			{ to: "x3y5" },
			{ to: "x4y18" },
			{ to: "x2y22" },
			{ to: "x7y22" },
			{ to: "x7y20" },
			{ to: "x1y16" },
			{ to: "x-10y10" }
		]
	},
	8: {
		name: "Orion",
		start_class: "x13y-11",
		steps: [
			{ from: "x13y1", to: "x6y5" },
			{ to: "x12y16" },
			{ to: "x9y20" },
			{ to: "x14y11" },
			{ to: "x13y8" },
			{ to: "x15y7" },
			{ to: "x17y10" },
			{ to: "x22y6" },
			{ to: "x27y6" },
			{ to: "x25y12" },
			{ to: "x22y14" },
			{ to: "x21y9" },
			{ to: "x18y12" },
			{ to: "x16y18" },
			{ to: "x21y18" },
			{ to: "x19y22" },
		]
	},
	length: 9
}