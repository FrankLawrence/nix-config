const state = (s) => (states[s.entity] || {}).state;
return (variables.speakers.find((s) => state(s) === 'playing') || variables.speakers.find((s) => state(s) === 'paused') || variables.speakers[0]).entity;
