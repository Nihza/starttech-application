 import axios from 'axios';


// export const apiClient = axios.create({
//     baseURL: API_BASE_URL,
//     withCredentials: true, // Crucial for httpOnly cookies
// });



export const apiClient = axios.create({
    baseURL: '/api/v1',
    withCredentials: true,
});