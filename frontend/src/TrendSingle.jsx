import { useEffect, useState } from 'react';
import axios from 'axios';
import { LineChart, Line, XAxis, YAxis, CartesianGrid, Tooltip, ResponsiveContainer } from 'recharts';

export default function TrendSingle({ cityId }) {
  const [data, setData] = useState([]);

  useEffect(() => {
    axios.get('http://localhost:8000/api/trend').then(res => {
      const target = res.data.find(c => c.id === cityId);
      setData(target ? target.data : []);
    });
  }, [cityId]);

  return (
    <ResponsiveContainer width="100%" height={120}>
      <LineChart data={data}>
        <CartesianGrid strokeDasharray="3 3" />
        <XAxis dataKey="date" fontSize={10} />
        <YAxis fontSize={10} />
        <Tooltip />
        <Line type="monotone" dataKey="temp_avg" stroke="#007acc" strokeWidth={2} dot={false} />
      </LineChart>
    </ResponsiveContainer>
  );
}
